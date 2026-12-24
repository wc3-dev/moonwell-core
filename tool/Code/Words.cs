using System.Text.RegularExpressions;

namespace Mw.Code;

/// <summary>
/// Puts what the type checker says into words that help, and leaves out what it is not sure of.
/// Where code has no types the checker guesses them, and then often finds a mistake in code that is
/// right. So only what rests on types that somebody has written is told: the game's, the core's or
/// the map's own.
/// </summary>
public sealed class Words
{
    private const string Nil = "this can be nil: check it first, or write `or` and another value";

    // Messages about types that the map has written, and about code that the checker can't read.
    private const string Certain = "^(Unknown type '|Generic type|Cannot cast|Redefinition)|"
        + "^(Duplicate|Incomplete|Malformed|Expected identifier)|^Expected .*(parsing|got <eof>)";

    private const string Library = "byte char find format gmatch gsub len lower match pack rep "
        + "reverse sub unpack upper concat insert move remove sort";

    private readonly string[] _names, _fields;
    private readonly HashSet<string> _handles, _types;
    private readonly Dictionary<string, string> _above; // a unit is a widget, and that a handle

    private readonly string _modules;

    /// <summary>Takes the names and types that a map has, and the folder of its modules.</summary>
    public Words(string define, string modules)
    {
        _modules = modules;
        string[] All(string pattern) => [.. Regex.Matches(define, pattern, RegexOptions.Multiline)
            .Select(m => m.Groups[1].Value).Distinct()];
        var types = define.Split('\n').Where(l => !l.StartsWith("declare "));
        _names = All(@"^declare (?:function )?(\w+)[<(:]");
        _fields = [.. types.SelectMany(l => Regex.Matches(l, @"\b\w+(?=: )")).Select(m => m.Value)];
        _handles = [.. All(@"^declare extern type (\w+)"), "number", "string", "boolean", "nil"];
        _types = [.. All(@"^export type (\w+)"), .. _handles];
        _above = Regex.Matches(define, @"(?m)^declare extern type (\w+) extends (\w+)")
            .ToDictionary(m => m.Groups[1].Value, m => m.Groups[2].Value);
    }

    /// <summary>
    /// What to tell of a message about this line of a file, or null. <paramref name="types"/> and
    /// <paramref name="fields"/> are those that the map's own files write.
    /// </summary>
    public string? Say(
        Found found, LuaFile file, string line, HashSet<string> types, HashSet<string> fields)
    {
        var message = Regex.Replace(found.Message.Trim(), @"\s+", " ");
        var place = (found.Line, found.Column);
        var m = Match.Empty;
        bool Is(string pattern) => (m = Regex.Match(message, pattern)).Success;
        string Of(string group) => m.Groups[group].Value;

        // whether a type is made of written ones; in what the core takes there may be any `T`
        bool Known(string type, bool taken = false)
        {
            type = Regex.Replace(type, "\"[^\"]*\"", "string");
            if (type is "nil" or "true" or "false" || Regex.IsMatch(type, "[~&:*]")) return false;
            return Regex.IsMatch(type, @"\w\w|->|\{\w") && Regex.Matches(type, @"\w+").All(
                n => _types.Contains(n.Value) || types.Contains(n.Value)
                    || (taken && (n.Length == 1 || n.Value == "any")));
        }

        if (Is("^Unknown global '(?<k>.+?)'")) return There("", Of("k"), _names);
        if (Is("^Unknown require"))
        {
            // of two in one line it is the one at this place
            var name = Regex.Match(line[Math.Min(found.Column, line.Length)..] + line,
                "require *\\(? *[\"']([^\"']*)").Groups[1].Value;
            if (!name.StartsWith('@')) return $"there is no code/{name}.luau";
            var (module, all) = (name[1..].Split('/')[0], Project.Folders(_modules));
            if (all.Contains(module)) return $"there is no {name[1..]}.luau in the modules";
            return Names.Like(module, all) is { } like
                ? $"there is no module @{module}: did you mean @{like}?"
                : $"there is no module @{module} in {_modules}: put it there, or name another "
                    + "folder as \"modules\" in mw.json";
        }

        if (Is("^Expected this to be unreachable")) // a field that the core knows nothing of
        {
            var before = line.PadRight(found.Column)[..found.Column];
            var field = Regex.Match(before, @"(\w+)\s*=\s*$").Groups[1].Value;
            return field == "" ? null : There("field ", field, _fields);
        }

        if (Is("^(?:Cannot add property|Key) '(?<k>\\w+)' .*(?:table|type) '(?<a>.+)'$")
            || Is("^Type '(?<a>.+)' does not have key '(?<k>\\w+)'"))
        {
            var (key, of) = (Of("k"), Of("a"));
            // a table may come later where there is a 0 or an empty text now
            if (of is "nil" or "boolean" or "number" or "unknown") return null;
            if (of == "string" && !line.Contains($":{key}")) return null;
            var function = Regex.IsMatch(of, @"^(<.*>)?\(.*\) -> ");
            if (function) return $"a function has no {key}: call it first, as in died()";
            if (of is "string" or "typeof(string)" or "typeof(table)")
            {
                return There("", key, Library.Split(' ')) + " in the game's Lua";
            }

            if (_handles.Contains(of))
            {
                return $"a {of} has no {key}: give it to one of the game's functions, "
                    + "as in GetUnitName(unit)";
            }

            var type = Regex.Match(of, @"^\w*").Value;
            var known = _types.Contains(type) || types.Contains(type);
            var guessed = Regex.IsMatch(of, @"^[A-Z]$|[|&]|^(?!setmetatable)\w+<"); // concat<...>
            return !known && (guessed || fields.Contains(key)) ? null
                : There("field ", key, [.. _fields, .. fields]);
        }

        if (Is("^Expected this to be (?:exactly )?'(?<a>.+?)',? but got '(?<b>.+?)'(;|$)"))
        {
            var (a, b) = (Of("a"), Of("b"));
            if (file.Guessed.Contains(place) || a == "nil") return null;
            var tables = Parts(a).All(IsTable);
            var text = Regex.Match(line[Math.Min(found.Column, line.Length)..], "^[\"'](\\w+)");
            var name = text.Groups[1].Value;
            if (tables && _names.Contains(name)) return $"write {name} without quotes";
            if (tables && fields.Contains(name))
            {
                return $"write {name} without quotes, with its module's name before it";
            }

            if (Known(a, true) && Known(b))
            {
                var act = Regex.IsMatch(a, @"^\([^|]*\) -> [^|]*$") && !b.Contains("->");
                return act ? "a function belongs here: write `function() return ... end`"
                    : Maybe(b) && Fits(b, a) ? Nil : m.Value.TrimEnd(';');
            }

            // a table or a function, whatever is in it, is never a unit or a number
            var table = Regex.IsMatch(b, @"^(\{[^~&]*\}|setmetatable<.*>|\(.*\) -> .*|\w{3,})$");
            var plain = _handles.Contains(b) || b is "unknown" or "true" or "false";
            return (table && !plain && Parts(a).All(_handles.Contains))
                || (tables && b != "nil" && _handles.Contains(b)) ? m.Value.TrimEnd(';') : null;
        }

        if (Is("^Operator '.+?' could not be applied to operands? of types? (?<a>.+?)"
            + "( and (?<b>.+?))?(?=;|$)"))
        {
            var both = new[] { Of("a"), Of("b") }.Where(t => t != "").ToList();
            if (!both.All(t => Known(t))) return null;
            var nil = both.All(t => Fits(t, "number | string")) && both.Any(Maybe);
            return nil ? Nil : m.Value;
        }

        if (Is("^Cannot compare unrelated types '(?<a>.+?)' and '(?<b>.+?)' with .*")
            || Is("^Types '(?<a>.+?)' and '(?<b>.+?)' cannot be compared.*"))
        {
            return Known(Of("a")) && Known(Of("b")) ? m.Value : null;
        }

        if (Is("^Value of type '(?<a>.+?)' could be nil")) // a function may be given a value later
        {
            return Known(Of("a")) && !Of("a").Contains("->") ? Nil : null;
        }

        if (Is("^Cannot call a value of type (?<a>.+)$"))
        {
            return !Known(Of("a")) || Of("a") == "boolean" ? null : Maybe(Of("a")) ? Nil
                : $"this is a {Of("a")}: it can't be called, and is no list for a loop";
        }

        if (Is("^Table type .* not compatible with type '(?<a>.+?)' because .*field '(?<k>.+?)'"))
        {
            var of = Of("a").Replace("Data", "");
            return Known(Of("a")) ? $"this {of} needs a field {Of("k")}" : null;
        }

        if (Is("^Argument count mismatch\\. (?<a>.+)$")) // a map's own function may do with fewer
        {
            var dot = Regex.Match(line, @"(\)?)\.(on|wait|ends|run) *\(").Groups;
            var own = dot[1].Value == "" && fields.Contains(dot[2].Value);
            if (dot[0].Success && !own) return $"write a colon: `:{dot[2].Value}(`";
            var called = Regex.Match(line[Math.Min(found.Column, line.Length)..], @"^\w+").Value;
            var known = file.Globals.Any(g => g.Line == found.Line && g.Name == called)
                || file.Bound.GetValueOrDefault(called)?.StartsWith('@') == true;
            return known ? Of("a") : null;
        }

        if (Is("^Not all codepaths")) return file.Typed.Contains(place) ? message : null;
        return Is(Certain) ? message : null;
    }

    // whether it is one of the core's or the tool's tables, such as Stat<unit, number>
    private bool IsTable(string type)
    {
        var name = Regex.Match(type, @"^\w*").Value;
        return _types.Contains(name) && !_handles.Contains(name);
    }

    private static string There(string kind, string name, string[] names)
    {
        var like = Names.Like(name, names.Where(n => n != name));
        return $"there is no {kind}{name}" + (like == null ? "" : $": did you mean {like}?");
    }

    private static bool Maybe(string type) => type.EndsWith('?') || type.EndsWith("| nil");

    private static List<string> Parts(string type) => [.. type.TrimEnd('?').Trim('(', ')')
        .Split('|').Select(t => t.Trim()).Where(t => t != "nil")];

    // whether one of these types is always one of those, but for nil
    private bool Fits(string type, string those) => Parts(type).All(one =>
    {
        while (!Parts(those).Contains(one))
        {
            if (!_above.TryGetValue(one, out one!)) return false;
        }

        return true;
    });
}
