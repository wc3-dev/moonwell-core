using System.Text;
using System.Text.RegularExpressions;
using MirrorImaged.Lua;
using Mw.Code;

namespace Mw;

/// <summary>A unit type, an ability or the like, with its values as the code gives them.</summary>
public sealed record Thing(
    string Kind, string Id, List<(string Name, int Rank, object Value)> Values)
{
    /// <summary>
    /// The fields that change only when the map is opened again, if the code sees to the others
    /// while the map plays, and to a thing that is newer than the open map.
    /// </summary>
    public List<string>? Fixed { get; set; }

    public string From => Value("from") as string ?? "";

    // a text for each level is a list
    public string Name => Value("name") as string ?? Value("tooltipNormal") as string ?? Id;

    public int Number(string name, int otherwise) => // what is no number is told of elsewhere
        Value(name) switch { int whole => whole, float part => (int)part, _ => otherwise };

    private object? Value(string name) => Values.FirstOrDefault(v => v.Name == name).Value;
}

/// <summary>
/// The object data that a map's code defines. The tool finds it by loading the map's files in a Lua
/// of its own, where the game's functions do nothing, and writes it behind the World Editor's.
/// </summary>
public static class Objects
{
    private static readonly Dictionary<string, (string File, bool Ranks)> Kinds = new()
    {
        ["unit"] = ("war3map.w3u", false), ["item"] = ("war3map.w3t", false),
        ["ability"] = ("war3map.w3a", true), ["buff"] = ("war3map.w3h", false),
        ["upgrade"] = ("war3map.w3q", true), ["destructable"] = ("war3map.w3b", false),
        ["doodad"] = ("war3map.w3d", true),
    };

    /// <summary>Runs the script that loads the map's files, and gives what they define.</summary>
    public static List<Thing> Find(string script, Names names)
    {
        var (things, wrong) = (new List<Thing>(), new List<string>());
        using var lua = new LuaState();
        lua["nothing"] = new LuaHandle("handle", 1, 1, false);
        lua.Register("put", a =>
        {
            if (a[0] is "wrong") wrong.Add((string)a[3]!);
            else if (a[0] is "object") things.Add(new Thing((string)a[1]!, (string)a[3]!, []));
            else if (a[0] is "fixed") things[^1].Fixed = [.. $"{a[3]}".Split(' ').Except([""])];
            else things[^1].Values.Add(((string)a[1]!, (int)a[2]!, a[3]!));
            return [];
        });
        try
        {
            lua.Run(Empty(names.Natives), "natives");
            lua.Run(script, "map");
        }
        catch (MirrorImaged.LuaException e)
        {
            wrong.Add(e.Message);
        }

        if (wrong.Count == 0) return things;
        throw new Problem(string.Join('\n', wrong)
            + "\n  as the map's files are loaded without the game, to find its object data");
    }

    /// <summary>
    /// The game's functions, each giving nothing, 0, "" or a thing, and its constants.
    /// </summary>
    public static string Empty(string natives)
    {
        static string Made(Match native)
        {
            var (name, type) = (native.Groups["name"].Value, native.Groups["type"].Value);
            var value = type switch
            {
                "()" => "", "number" => name.StartsWith("GetRectMax") ? "1024" : "0",
                "string" => name.EndsWith("Name") ? "'name'" : "''",
                "boolean" => "false", _ => "nothing",
            };
            return native.Groups["takes"].Success ? $"function {name}() return {value} end\n"
                : $"{name} = {value}\n";
        }

        var each = Regex.Matches(natives,
            @"(?m)^declare (function )?(?<name>\w+)(?<takes>\(.*\))?: (?<type>\w+|\(\))$");
        return string.Concat(each.Select(Made)) + """
            function FourCC(s) return (string.unpack('>i4', s .. '    ')) end
            function __jarray(v) return setmetatable({}, { __index = function() return v end }) end
            -- chance is the same each time, so that object data made with it doesn't change
            local n = 7
            function GetRandomReal(a, b) n = n * 75 % 65537 return a + (b - a) * n / 65537 end
            function GetRandomInt(a, b) return math.floor(GetRandomReal(a, b + 1)) end
            function math.random(a, b)
              return a and GetRandomInt(b and a or 1, b or a) or GetRandomReal(0, 1)
            end

            """;
    }

    /// <summary>The World Editor's object files with the things added, by their names.</summary>
    public static Dictionary<string, byte[]> Write(string map, List<Thing> things, Names names)
    {
        foreach (var same in things.GroupBy(t => t.Id).Where(g => g.Count() > 1))
        {
            var those = string.Join(" and ", same.Select(t => $"\"{t.Name}\""));
            throw new Problem($"{those} have the same id, {same.Key}");
        }

        // the game makes no difference between WAR3MAP.W3I and war3map.w3i
        var files = new Dictionary<string, byte[]>(StringComparer.OrdinalIgnoreCase);
        foreach (var kind in things.GroupBy(t => t.Kind))
        {
            var (name, ranks) = Kinds[kind.Key];
            var path = Path.Combine(map, name);
            var file = new ObjectFile(File.Exists(path) ? Project.Bytes(path) : null, ranks);
            foreach (var thing in kind)
            {
                var (id, from) = (thing.Id, thing.From);
                var no = new[] { id, from }.Where(c => !Regex.IsMatch(c, @"^[A-Za-z0-9]{4}\z"));
                var wrong = no.Any() ? $"\"{no.First()}\" is not a code of four letters and digits"
                    : file.Has(id) ? $"the World Editor's data has the id {id} too"
                    : file.Has(from) || things.Any(t => t.Id == from)
                        ? $"{from} is one of the map's own: a copy is made of one of the game's"
                    : kind.Key != "unit" || char.IsUpper(id[0]) == char.IsUpper(from[0]) ? null
                    : $"{from} is {(char.IsUpper(id[0]) ? "no" : "a")} hero: a capital makes one";
                if (wrong != null) throw Wrong(thing, wrong);
                file.Add(from, id, Fields(thing, names, ranks));
            }

            files[name] = file.Bytes();
        }

        return files;
    }

    private static Problem Wrong(Thing thing, string message) =>
        new($"\"{thing.Name}\": {message}");

    private static List<Change> Fields(Thing thing, Names names, bool ranks)
    {
        // no ability of the game's has more than 6 levels
        var most = Math.Max(thing.Kind == "doodad" ? 10 : 6, thing.Values.Max(v => v.Rank));
        var levels = thing.Number("levels", most); // a value for all levels is written for each
        var changes = new List<Change>();
        Field Of(string name) => names.Fields[thing.Kind].GetValueOrDefault(name)
            ?? throw Wrong(thing, $"there is no field {name}");
        thing.Fixed?.ForEach(name => Of(name));
        var values = thing.Values.Where(v => v.Name is not ("id" or "from"));
        foreach (var (name, rank, value) in values.OrderBy(v => v.Name, StringComparer.Ordinal))
        {
            var field = Of(name);
            var made = (field.Type, value) switch
            {
                ("bool", bool yes) => yes ? 1 : 0,
                ("int", float number) => number == MathF.Floor(number) ? (int)number
                    : throw Wrong(thing, $"{name} takes whole numbers, not {number}"),
                ("real" or "unreal", int number) => (float)number,
                ("int", int) or ("real" or "unreal", float) or ("string", string) => value,
                _ => throw Wrong(thing, $"{name} takes a {field.One}, not {value}"),
            };
            foreach (var r in field.Levels && rank == 0 ? Enumerable.Range(1, levels) : [rank])
            {
                var level = ranks && field.Levels ? r : 0;
                changes.Add(new Change(field.Id, field.Type == "unreal", level, field.Data, made));
            }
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

    private static string Code(BinaryReader reader) =>
        Encoding.Latin1.GetString(reader.ReadBytes(4));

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

    /// <summary>Whether the World Editor's file has an object of its own with this id.</summary>
    public bool Has(string id) => _ids.Contains(id);

    /// <summary>Adds a copy of an object under an id that the file has not.</summary>
    public void Add(string from, string id, List<Change> changes)
    {
        _own++;
        using var writer = new BinaryWriter(_added, Encoding.Latin1, true);
        // one field's code has three letters
        void Code(string code) => writer.Write(Encoding.Latin1.GetBytes(code.PadRight(4, '\0')));
        Code(from);
        Code(id);
        if (_version >= 3) writer.Write(1L); // one set of changes, 1 0
        writer.Write(changes.Count);
        foreach (var change in changes)
        {
            Code(change.Field);
            writer.Write(change.Value switch { int => 0, float => change.Unreal ? 2 : 1, _ => 3 });
            if (_ranks) writer.Write(change.Rank);
            if (_ranks) writer.Write(change.Data);
            if (change.Value is int whole) writer.Write(whole);
            else if (change.Value is float real) writer.Write(real);
            else writer.Write(Encoding.UTF8.GetBytes((string)change.Value + "\0"));
            writer.Write(0);
        }
    }

    public byte[] Bytes()
    {
        var file = _before.Concat(_added.ToArray()).ToArray();
        BitConverter.TryWriteBytes(file.AsSpan(_count), _own);
        return file;
    }
}
