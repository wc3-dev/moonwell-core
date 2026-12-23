using System.Text;
using System.Text.RegularExpressions;

namespace Mw.Code;

/// <summary>A field of the World Editor's: <c>hitPointsMaximumBase</c> is <c>uhpm</c>.</summary>
public sealed record Field(string Kind, string Id, string Type, bool Levels, int Data, string Name)
{
    public string Luau
    {
        get
        {
            var one = Type switch
            {
                "int" or "real" or "unreal" => "number",
                "bool" => "boolean",
                _ => "string",
            };
            return Levels ? $"({one} | {{{one}}})?" : one + "?";
        }
    }
}

/// <summary>
/// All names that code can use: the game's functions, the World Editor's fields and what the core's
/// own files define. The core sees every function of the game. A map does not see those the core
/// has taken over.
/// </summary>
public sealed class Names
{
    private readonly string _natives, _types;
    private readonly HashSet<string> _blizzard;

    public Names(string folder)
    {
        string Data(string name) => File.ReadAllText(Path.Combine(folder, "data", name)).Replace("\r", "");
        _natives = Data("natives.d.luau") + Data("lua.d.luau"); // Luau's own math differs from Lua's
        Lists = Data("natives.txt").Split('\n', StringSplitOptions.RemoveEmptyEntries)
            .Select(l => l.Split(' ', 2)).ToDictionary(l => l[0], l => l[1]);
        _blizzard = [.. Lists["blizzard"].Split(' ')];
        foreach (var line in Data("instead.txt").Split('\n', StringSplitOptions.RemoveEmptyEntries))
        {
            var (use, names) = (line[..line.IndexOf(':')], line[(line.IndexOf(':') + 1)..]);
            foreach (var name in names.Split(' ', StringSplitOptions.RemoveEmptyEntries)) Instead[name] = use;
        }

        Orders = Data("orders.txt").Split('\n', StringSplitOptions.RemoveEmptyEntries);
        Fields = Data("fields.txt").Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(l => l.Split(' '))
            .Select(f => new Field(f[0], f[1], f[2], f[3] == "1", int.Parse(f[4]), f[5]))
            .GroupBy(f => f.Kind).ToDictionary(g => g.Key, g => g.ToDictionary(f => f.Name));
        _types = string.Join('\n', Fields.Select(k => Type(k.Key, k.Value.Values)))
            + "\nexport type AbilityFields = { " + FieldsOf(Fields["ability"].Values) + " }\n";
    }

    /// <summary>The game's functions by what they do: changes, own, private and blizzard.</summary>
    public Dictionary<string, string> Lists { get; }

    /// <summary>What to use instead of a name that maps don't have; nothing if there is no other.</summary>
    public Dictionary<string, string> Instead { get; } = [];

    public Dictionary<string, Dictionary<string, Field>> Fields { get; }

    /// <summary>The types of the game's own functions.</summary>
    public string Natives => _natives;

    /// <summary>Orders that a spell can be given by, the ones that the game itself uses least first.</summary>
    public string[] Orders { get; }

    private static string FieldsOf(IEnumerable<Field> fields) =>
        string.Join(", ", fields.Select(f => $"{f.Name}: {f.Luau}")) + ", [string]: never";

    private static string Type(string kind, IEnumerable<Field> fields)
    {
        var lives = kind == "unit" ? "lives: ((unit: unit) -> ())?, " : "";
        return $"export type {char.ToUpperInvariant(kind[0])}{kind[1..]}Type = "
            + $"{{ id: string, from: string, {lives}{FieldsOf(fields)} }}";
    }

    /// <summary>What the core's own files can use.</summary>
    public Definition ForCore(IEnumerable<string> declares) =>
        new("core", $"{_natives}{_types}{Bare}{string.Join('\n', declares)}\n");

    // what only the core and the tool use
    private const string Bare = "declare inner: any\ndeclare function load(...: any): (any, string?)\n";

    /// <summary>What a map can use, with what the World Editor's script calls its things.</summary>
    public Definition ForMap(IEnumerable<string> declares, string worldEditor)
    {
        var text = new StringBuilder(_types);
        foreach (var line in _natives.Split('\n'))
        {
            var name = Regex.Match(line, @"^declare function (\w+)").Groups[1].Value;
            if (!Instead.ContainsKey(name)) text.Append(line).Append('\n');
        }

        foreach (var name in Regex.Matches(worldEditor, @"^(gg_(\w+?)_\w+)\s*=", RegexOptions.Multiline)
            .Select(m => (All: m.Groups[1].Value, Kind: m.Groups[2].Value)).Distinct())
        {
            var type = name.Kind switch
            {
                "rct" => "rect", "unit" => "unit", "item" => "item", "dest" => "destructable",
                "snd" => "sound", "cam" => "camerasetup", _ => null,
            };
            if (type != null) text.Append($"declare {name.All}: {type}\n");
        }

        return new Definition("map", text.AppendJoin('\n', declares).Append('\n').ToString());
    }

    /// <summary>Says why a name is not there and what to use, or null if nothing is known of it.</summary>
    public string? Missing(string name)
    {
        if (Instead.TryGetValue(name, out var use))
        {
            return use == "" ? $"there is no {name} in the game's Lua" : $"{name} is not for maps: use {use}";
        }

        return _blizzard.Contains(name) ? $"{name} is one of Blizzard.j's: use the game's own function" : null;
    }

    /// <summary>Whether a name of the core's makes object data.</summary>
    public bool Makes(string name) => name == "spell" || (name.EndsWith("Type") && Fields.ContainsKey(name[..^4]));

    /// <summary>The name in a list that is most like a mistyped one, or null.</summary>
    public static string? Like(string name, IEnumerable<string> names)
    {
        var most = 1 + name.Length / 5;
        return names.Select(n => (Name: n, Far: Far(name.ToLowerInvariant(), n.ToLowerInvariant(), most)))
            .Where(n => n.Far <= most).OrderBy(n => n.Far).Select(n => n.Name).FirstOrDefault();
    }

    // how many letters differ, or more than `most`
    private static int Far(string a, string b, int most)
    {
        if (Math.Abs(a.Length - b.Length) > most) return most + 1;
        var row = Enumerable.Range(0, b.Length + 1).ToArray();
        for (var i = 1; i <= a.Length; i++)
        {
            var corner = row[0];
            row[0] = i;
            for (var j = 1; j <= b.Length; j++)
            {
                var step = Math.Min(Math.Min(row[j], row[j - 1]) + 1, corner + (a[i - 1] == b[j - 1] ? 0 : 1));
                (corner, row[j]) = (row[j], step);
            }
        }

        return row[^1];
    }
}
