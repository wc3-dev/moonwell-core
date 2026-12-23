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
/// All names that code can use: the game's functions, the World Editor's fields and what the
/// core's own files define. The core sees every function of the game. A map does not see those the
/// core has taken over.
/// </summary>
public sealed class Names
{
    private readonly string _natives, _types;
    private readonly HashSet<string> _blizzard;

    public Names(string folder)
    {
        string Data(string name) =>
            File.ReadAllText(Path.Combine(folder, "data", name)).Replace("\r", "");
        string[] Lines(string name) => Data(name).TrimEnd('\n').Split('\n');
        _natives = Data("natives.d.luau") + Data("lua.d.luau"); // Luau's own math is not Lua's
        Lists = Lines("natives.txt").Select(l => l.Split(' ', 2))
            .ToDictionary(l => l[0], l => l[1]);
        _blizzard = [.. Lists["blizzard"].Split(' ')];
        foreach (var line in Lines("instead.txt").Select(l => l.Split(':', 2)))
        {
            var names = line[1].Split(' ', StringSplitOptions.RemoveEmptyEntries);
            foreach (var name in names) Instead[name] = line[0];
        }

        Orders = Lines("orders.txt");
        Fields = Lines("fields.txt").Select(l => l.Split(' '))
            .Select(f => new Field(f[0], f[1], f[2], f[3] == "1", int.Parse(f[4]), f[5]))
            .GroupBy(f => f.Kind).ToDictionary(g => g.Key, g => g.ToDictionary(f => f.Name));
        _types = string.Concat(Fields.Select(k => Type(k.Key, k.Value.Values))) + Given("Spell")
            + $"export type AbilityFields = {{ {FieldsOf(Fields["ability"].Values)} }}\n";
    }

    /// <summary>The game's functions by what they do: changes, own, private and blizzard.</summary>
    public Dictionary<string, string> Lists { get; }

    /// <summary>What to use instead of a name that maps don't have, or nothing.</summary>
    public Dictionary<string, string> Instead { get; } = [];

    public Dictionary<string, Dictionary<string, Field>> Fields { get; }

    /// <summary>The types of the game's own functions.</summary>
    public string Natives => _natives;

    /// <summary>The orders that spells can have, those that the game uses least first.</summary>
    public string[] Orders { get; }

    private static string FieldsOf(IEnumerable<Field> fields) =>
        string.Join(", ", fields.Select(f => $"{f.Name}: {f.Luau}")) + ", [string]: never";

    private static string Type(string kind, IEnumerable<Field> fields)
    {
        var code = kind switch
        {
            "unit" => "lives: ((unit: unit) -> ())?, ",
            "item" => "carried: ((unit: unit, item: item) -> ())?, ",
            _ => "",
        };
        var name = char.ToUpperInvariant(kind[0]) + kind[1..];
        return $"export type {name}Data = {{ id: string, from: string, {code}"
            + $"{FieldsOf(fields)} }}\n{Given(name + "Type")}";
    }

    // What a function gives for such data. The checker can't tell which fields it has.
    private static string Given(string type) =>
        $"declare extern type {type} with\n  id: string\n  [string]: any\nend\n";

    /// <summary>What the core's own files can use.</summary>
    public Definition ForCore(IEnumerable<string> declares) =>
        new("core", $"{_natives}{_types}{Bare}{string.Join('\n', declares)}\n");

    private const string Open = $"declare {Luau.Nil}: any\ndeclare {Luau.False}: any\n";

    // what only the core and the tool use
    private const string Bare =
        $"{Open}declare inner: any\ndeclare function load(...: any): (any, string?)\n";

    /// <summary>What a map can use, with what the World Editor's script calls its things.</summary>
    public Definition ForMap(IEnumerable<string> declares, string worldEditor)
    {
        var text = new StringBuilder(_types).Append(Open);
        foreach (var line in _natives.Split('\n'))
        {
            var name = Regex.Match(line, @"^declare function (\w+)").Groups[1].Value;
            if (!Instead.ContainsKey(name)) text.Append(line).Append('\n');
        }

        var theirs = Regex.Matches(worldEditor, @"(?m)^gg_([a-z]+)_\w+(?=\s*=)");
        foreach (var name in theirs.DistinctBy(m => m.Value))
        {
            var type = name.Groups[1].Value switch
            {
                "rct" => "rect", "unit" => "unit", "item" => "item", "dest" => "destructable",
                "snd" => "sound", "cam" => "camerasetup", _ => null,
            };
            if (type != null) text.Append($"declare {name.Value}: {type}\n");
        }

        return new Definition("map", text.AppendJoin('\n', declares).Append('\n').ToString());
    }

    /// <summary>Says why a name is not there and what to use, if that is known.</summary>
    public string? Missing(string name)
    {
        if (Instead.TryGetValue(name, out var use))
        {
            return use == "" ? $"there is no {name} in the game's Lua"
                : $"{name} is not for maps: use {use}";
        }

        return !_blizzard.Contains(name) ? null
            : $"{name} is one of Blizzard.j's: use the game's own function";
    }

    /// <summary>What to call on what this function of the core's gives, if it needs that.</summary>
    public static string? Needs(string name) => name switch
    {
        "each" or "during" => ":run(name, body)",
        "died" or "hit" or "wound" or "hurt" => ":on(body), :wait() or :ends()",
        _ => null,
    };

    /// <summary>Whether a name of the core's makes object data.</summary>
    public bool Makes(string name) =>
        name == "spell" || (name.EndsWith("Type") && Fields.ContainsKey(name[..^4]));

    /// <summary>The name in a list that is most like a mistyped one, or null.</summary>
    public static string? Like(string name, IEnumerable<string> names)
    {
        var (most, low) = (1 + name.Length / 5, name.ToLowerInvariant());
        return name.Length < 3 ? null : names.Where(n => Math.Abs(n.Length - name.Length) <= most)
            .Select(n => (Name: n, Far: Far(low, n.ToLowerInvariant())))
            .Where(n => n.Far <= most).OrderBy(n => n.Far).Select(n => n.Name).FirstOrDefault();
    }

    // how many letters are wrong, left out, too many or swapped
    private static int Far(string a, string b)
    {
        var far = new int[a.Length + 1, b.Length + 1];
        for (var i = 0; i <= a.Length; i++) far[i, 0] = i;
        for (var j = 0; j <= b.Length; j++) far[0, j] = j;
        for (var i = 1; i <= a.Length; i++)
        {
            for (var j = 1; j <= b.Length; j++)
            {
                var wrong = far[i - 1, j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
                far[i, j] = Math.Min(wrong, Math.Min(far[i - 1, j], far[i, j - 1]) + 1);
                var swapped = i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1];
                if (swapped) far[i, j] = Math.Min(far[i, j], far[i - 2, j - 2] + 1);
            }
        }

        return far[a.Length, b.Length];
    }
}
