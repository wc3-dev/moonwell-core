using System.Text;
using MirrorImaged.Lua;
using Mw.Code;

namespace Mw;

/// <summary>A unit type, a spell or the like: its values as the code gives them, by name and rank.</summary>
public sealed record Thing(string Kind, string Id, List<(string Name, int Rank, object Value)> Values)
{
    public string From => Text("from") ?? "";
    public string Name => Text("name") ?? Id;
    public string? Text(string name) => Values.FirstOrDefault(v => v.Name == name).Value as string;

    /// <summary>How many ranks a spell has.</summary>
    public int Ranks => Values.FirstOrDefault(v => v.Name == "ranks").Value is { } ranks ? (int)Convert.ToSingle(ranks) : 1;

    public string Target => Text("target") ?? "none";
}

/// <summary>
/// The object data that a map's code defines. The tool finds it by loading the map's files in a Lua
/// of its own, where the game's functions do nothing, and writes it behind the World Editor's.
/// </summary>
public static class Objects
{
    private static readonly Dictionary<string, (string File, bool Ranks)> Kinds = new()
    {
        ["unit"] = ("war3map.w3u", false), ["item"] = ("war3map.w3t", false), ["ability"] = ("war3map.w3a", true),
        ["buff"] = ("war3map.w3h", false), ["upgrade"] = ("war3map.w3q", true),
        ["destructable"] = ("war3map.w3b", false), ["doodad"] = ("war3map.w3d", true),
    };

    /// <summary>Loads the map's files, given as the script that starts them, and gives what they define.</summary>
    public static List<Thing> Find(string script, string load, Names names)
    {
        var things = new List<Thing>();
        var wrong = new List<string>();
        using var lua = new LuaState();
        lua["nothing"] = new LuaHandle("handle", 1, 1, false);
        lua.Register("put", a =>
        {
            if (a[0] is "tell") wrong.Add(((string)a[3]!).Replace("ERROR ", ""));
            else if (a[0] is "object") things.Add(new Thing((string)a[1]!, (string)a[3]!, []));
            else things[^1].Values.Add(((string)a[1]!, (int)a[2]!, a[3]!));
            return [];
        });
        try
        {
            lua.Run(Empty(names.Natives), "natives");
            lua.Run(script + "\n" + load, "map");
        }
        catch (MirrorImaged.LuaException e)
        {
            wrong.Add(e.Message);
        }

        if (wrong.Count > 0) throw new Problem(string.Join('\n', wrong) + "\n  as the map's files are loaded without the game, to find its object data");
        return things;
    }

    // The game's functions, each giving nothing, 0, "" or a thing, and its constants.
    private static string Empty(string natives)
    {
        static string Value(string type) => type switch
        {
            "()" => "", "number" => "0", "string" => "''", "boolean" => "false", _ => "nothing",
        };

        var text = new StringBuilder("function FourCC(s) return (string.unpack('>i4', s)) end\n");
        foreach (var line in natives.Split('\n'))
        {
            if (line.StartsWith("declare function ") && !line.StartsWith("declare function FourCC"))
            {
                var name = line[17..line.IndexOf('(')];
                text.Append($"function {name}() return {Value(line[(line.LastIndexOf("): ") + 3)..])} end\n");
            }
            else if (line.StartsWith("declare ") && line.IndexOf(": ") is var at and > 0 && !line.Contains('(') && !line.EndsWith('{'))
            {
                text.Append($"{line[8..at]} = {Value(line[(at + 2)..])}\n");
            }
        }

        return text.ToString();
    }

    /// <summary>The files with the World Editor's object data and the things, by their name in the map.</summary>
    public static Dictionary<string, byte[]> Write(string map, IReadOnlyList<Thing> things, Names names)
    {
        foreach (var same in things.GroupBy(t => t.Id).Where(g => g.Count() > 1))
        {
            throw new Problem($"{string.Join(" and ", same.Select(t => $"\"{t.Name}\""))} have the same id, {same.Key}");
        }

        var files = new Dictionary<string, byte[]>();
        foreach (var kind in things.GroupBy(t => t.Kind))
        {
            var (name, ranks) = Kinds[kind.Key];
            var path = Path.Combine(map, name);
            var file = new ObjectFile(File.Exists(path) ? File.ReadAllBytes(path) : null, ranks);
            foreach (var thing in kind)
            {
                if (thing.Id.Length != 4 || thing.From.Length != 4)
                {
                    throw new Problem($"\"{thing.Name}\": id and from are codes of four letters, not \"{thing.Id}\" and \"{thing.From}\"");
                }

                if (!file.Add(thing.From, thing.Id, Fields(thing, names, ranks)))
                {
                    throw new Problem($"\"{thing.Name}\": the World Editor's data has the id {thing.Id} too");
                }
            }

            files[name] = file.Bytes();
        }

        return files;
    }

    private static List<Change> Fields(Thing thing, Names names, bool ranks)
    {
        var fields = names.Fields[thing.Kind];
        var levels = thing.Values.Where(v => v.Name == "levels").Select(v => (int)Convert.ToSingle(v.Value)).FirstOrDefault();
        if (levels == 0) levels = Math.Max(thing.Kind == "doodad" ? 10 : 4, thing.Values.Max(v => v.Rank));
        var changes = new List<Change>();
        foreach (var (name, rank, value) in thing.Values.Where(v => v.Name is not ("id" or "from")).OrderBy(v => v.Name, StringComparer.Ordinal))
        {
            var field = fields.GetValueOrDefault(name) ?? throw new Problem($"\"{thing.Name}\": there is no field {name}");
            var made = value switch
            {
                bool yes => (object)(yes ? 1 : 0),
                float number when field.Type is "int" => number == MathF.Floor(number) ? (int)number
                    : throw new Problem($"\"{thing.Name}\": {name} takes whole numbers, not {number}"),
                int number when field.Type is "real" or "unreal" => (float)number,
                _ => value,
            };
            var all = field.Levels && rank == 0 ? Enumerable.Range(1, levels) : [rank];
            changes.AddRange(all.Select(r => new Change(field.Id, field.Type == "unreal", ranks && field.Levels ? r : 0, field.Data, made)));
        }

        return changes;
    }
}

/// <summary>One changed field of an object. A rank of 0 stands for a field without ranks.</summary>
public sealed record Change(string Field, bool Unreal, int Rank, int Data, object Value);

/// <summary>One of the World Editor's object files, which objects can be added to.</summary>
public sealed class ObjectFile
{
    private readonly byte[] _before;
    private readonly bool _ranks;
    private readonly int _count, _version; // where the number of a map's own objects stands
    private readonly HashSet<string> _ids = [];
    private readonly MemoryStream _added = new();
    private int _own;

    public ObjectFile(byte[]? file, bool ranks)
    {
        _ranks = ranks;
        _before = file ?? [3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
        using var reader = new BinaryReader(new MemoryStream(_before), Encoding.Latin1);
        _version = reader.ReadInt32();
        for (var i = reader.ReadInt32(); i > 0; i--) Skip(reader);
        _count = (int)reader.BaseStream.Position;
        _own = reader.ReadInt32();
        for (var i = 0; i < _own; i++) _ids.Add(Skip(reader));
    }

    private static string Code(BinaryReader reader) => Encoding.Latin1.GetString(reader.ReadBytes(4));

    private string Skip(BinaryReader reader) // one object; gives its id
    {
        Code(reader);
        var id = Code(reader);
        for (var sets = _version < 3 ? 1 : reader.ReadInt32(); sets > 0; sets--)
        {
            if (_version >= 3) reader.ReadInt32();
            for (var changes = reader.ReadInt32(); changes > 0; changes--)
            {
                Code(reader);
                var type = reader.ReadInt32();
                if (_ranks) reader.ReadInt64();
                if (type < 3) reader.ReadInt32();
                else while (reader.ReadByte() != 0) { }
                reader.ReadInt32();
            }
        }

        return id;
    }

    /// <summary>Adds a copy of an object. Says no if the file has the id already.</summary>
    public bool Add(string from, string id, List<Change> changes)
    {
        if (!_ids.Add(id)) return false;
        _own++;
        using var writer = new BinaryWriter(_added, Encoding.Latin1, true);
        void Code(string code) => writer.Write(Encoding.Latin1.GetBytes(code));
        Code(from);
        Code(id);
        if (_version >= 3)
        {
            writer.Write(1);
            writer.Write(0);
        }

        writer.Write(changes.Count);
        foreach (var change in changes)
        {
            Code(change.Field);
            writer.Write(change.Value switch { int => 0, float => change.Unreal ? 2 : 1, _ => 3 });
            if (_ranks)
            {
                writer.Write(change.Rank);
                writer.Write(change.Data);
            }

            if (change.Value is int whole) writer.Write(whole);
            else if (change.Value is float real) writer.Write(real);
            else writer.Write(Encoding.UTF8.GetBytes((string)change.Value + "\0"));
            writer.Write(0);
        }

        return true;
    }

    public byte[] Bytes()
    {
        var file = _before.Concat(_added.ToArray()).ToArray();
        BitConverter.TryWriteBytes(file.AsSpan(_count), _own);
        return file;
    }
}
