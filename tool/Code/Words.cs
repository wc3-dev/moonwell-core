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
    private const string Give = "give it to one of the game's functions, as in GetUnitName(unit)";

    // Messages about types that the map has written, and those about code that can't be read.
    private const string Certain = "^(Unknown type '|Generic type|Redefin|Duplicate|.* constant and"
        + "|Not all codepaths"
        + "|Cannot cast (?!'setmetatable<any, ))"; // that can be any table
    private const int Syntax = 1014;

    private const string Library = "byte char find format gmatch gsub len lower match pack rep "
        + "reverse sub unpack upper concat insert move remove sort";

    private readonly string[] _names, _fields;
    private readonly HashSet<string> _handles, _types;
    private readonly Dictionary<string, string> _above; // a unit is a widget, and that a handle

    private readonly Project _project;

    /// <summary>Takes the names and types that a map has, and its folders.</summary>
    public Words(string define, Project project)
    {
        _project = project;
        string[] All(string pattern) => [.. Regex.Matches(define, pattern, RegexOptions.Multiline)
            .Select(m => m.Groups[1].Value).Distinct()];
        var types = define.Split('\n').Where(l => !l.StartsWith("declare "));
        _names = All(@"^declare (?:function )?([A-Za-z]\w*)[<(:]");
        _fields = [.. types.SelectMany(l => Regex.Matches(l, @"\b\w+(?=: )")).Select(m => m.Value)];
        _handles = [.. All(@"^declare extern type (\w+)"), "number", "string", "boolean", "nil"];
        _types = [.. All(@"^export type (\w+)"), .. _handles];
        _above = Regex.Matches(define, @"(?m)^declare extern type (\w+) extends (\w+)")
            .ToDictionary(m => m.Groups[1].Value, m => m.Groups[2].Value);
    }

    /// <summary>
    /// What to tell of a message about a file, or null. <paramref name="types"/> and
    /// <paramref name="fields"/> are those that the map's own files write.
    /// </summary>
    public string? Say(Found found, LuaFile file, HashSet<string> types, HashSet<string> fields)
    {
        var text = file.Text;
        var message = Regex.Replace(found.Message.Trim(), @"\s+", " ");
        var place = file.Place(found.Line, found.Column);
        if (place < 0 || place >= text.Length) return null; // it is about what was added
        var end = Math.Max(place, file.Place(found.EndLine, found.EndColumn - 1) + 1);
        var part = text[place..end]; // that the message is about
        var line = text.Split('\n')[found.Line - 1];
        var m = Match.Empty;
        bool Is(string pattern) => (m = Regex.Match(message, pattern)).Success;
        string Of(string group) => m.Groups[group].Value;
        // how many fields in the part, with this behind them, are surely there
        int Sure(string behind) => file.Sure.Count(
            s => s > place && s <= end && Regex.IsMatch(text[s..end], "^" + behind));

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
            var name = Regex.Match(part, "[\"']([^\"']*)[\"'] *\\)?$").Groups[1].Value;
            if (name == "") return "a file can only be required by its whole name";
            if (!name.StartsWith('@')) return $"there is no code/{name}.luau";
            var (module, all) = (name[1..].Split('/')[0], Project.Folders(_project.Modules));
            if (all.Contains(module)) return $"there is no {name[1..]}.luau in the modules";
            return Names.Like(module, all) is { } like
                ? $"there is no module @{module}: did you mean @{like}?"
                : $"there is no module @{module} in {_project.Modules}: put it there, or name "
                    + "another folder as \"modules\" in mw.json";
        }

        if (Is("^Expected this to be unreachable")) // a field that the core knows nothing of
        {
            var set = Regex.Match(text[..place], @"(\w+)\s*=\s*$", RegexOptions.RightToLeft);
            return set.Success ? There("field ", set.Groups[1].Value, _fields) : null;
        }

        if (Is("^(?:Cannot add property|Key) '(?<k>\\w+)' .*(?:table|type) '(?<a>.+)'$")
            || Is("^Type '(?<a>.+)' does not have key '(?<k>\\w+)'"))
        {
            var (key, of, list) = (Of("k"), Of("a"), Regex.Match(part, @"^(.*)\.\w+$").Groups[1]);
            if (file.Open.Contains(list.Value)) return null;
            // a table may come later where there is a 0 or an empty text now
            if (of is "nil" or "boolean" or "number" or "unknown") return null;
            if (Parts(of) is { Count: > 1 } kinds && kinds.Any(_handles.Contains)) return null;
            if (of == "string" && !line.Contains($":{key}")) return null;
            var function = Regex.IsMatch(of, @"^(<.*>)?\(.*\) -> ");
            if (function) return $"a function has no {key}: call it first, as in died()";
            if (of is "string" or "typeof(string)" or "typeof(table)")
            {
                return !message.StartsWith("Cannot add")
                    ? There("", key, Library.Split(' ')) + " in the game's Lua"
                    : $"`{list}` takes no additions: write `local function {key}`";
            }

            if (_handles.Contains(of)) return $"a {of} has no {key}: {Give}";
            var type = Regex.Match(of, @"^\w*").Value;
            var known = _types.Contains(type) || types.Contains(type);
            var guessed = Regex.IsMatch(of, @"^[A-Z]$|[|&]|^(?!setmetatable)\w+<"); // concat<...>
            return !known && (guessed || fields.Contains(key)) ? null
                : There("field ", key, [.. _fields, .. fields]);
        }

        if (Is("^Expected this to be (?:exactly )?'(?<a>.+?)',? but got '(?<b>.+?)'(;|$)"))
        {
            var (a, b) = (Of("a"), Of("b"));
            if (file.Guessed.Contains(place) || a == "nil" || Either(b, a)) return null;
            // what a return leaves out is nil, and how much a pattern finds nobody knows
            var (more, enough) = (Values(b).Length - Values(a).Length, Enough(b, a));
            if ((more < 0 && enough) || b.StartsWith("...")) return null;
            const string First = "this gives more than one value: put it in parentheses";
            if (more > 0 && enough && part.EndsWith(')')) return First;
            const string Function = @"^\((.*)\) -> (.*)$"; // one may take fewer than it is given
            var (due, has) = (Regex.Match(a, Function).Groups, Regex.Match(b, Function).Groups);
            var fewer = Values(has[1].Value).Length < Values(due[1].Value).Length;
            var fits = Enough(due[1].Value, has[1].Value) && Fits(has[2].Value, due[2].Value);
            if (fewer && fits) return null;
            var tables = Parts(a).All(IsTable);
            var name = Regex.Match(part, "^[\"'](\\w+)").Groups[1].Value;
            var bare = $"write {name} without quotes";
            if (tables && _names.Contains(name)) return bare;
            if (tables && fields.Contains(name)) return $"{bare}, with its module's name before it";
            if (Known(a, true) && Known(b))
            {
                var act = Regex.IsMatch(a, @"^\([^|]*\) -> [^|]*$") && !b.Contains("->");
                return act ? "a function belongs here: write `function() return ... end`"
                    : !Maybe(b) || !Fits(b, a) ? m.Value.TrimEnd(';')
                    : Sure("$") > 0 ? null : Nil;
            }

            // a table or a function, whatever is in it, is never a unit or a number
            var table = Regex.IsMatch(b, @"^(\{[^~&]*\}|setmetatable<.*>|\(.*\) -> .*|\w{3,})$");
            var plain = _handles.Contains(b) || b is "unknown" or "true" or "false";
            return (table && !plain && Parts(a).All(_handles.Contains))
                || (tables && b != "nil" && _handles.Contains(b)) ? m.Value.TrimEnd(';') : null;
        }

        if (Is("^Operator '#'.*[?]")) return null; // it is told once more, as one that can be nil
        // it is told of all that uses what this gives too: that has the sign only in parentheses
        const string Inner = @"\((?:[^()]|(?<o>\()|(?<-o>\)))*(?(o)(?!))\)";
        var other = Is("^Operator '(?<s>.+?)'") && (Regex.IsMatch(part, "^(local )?function")
            || !Regex.Replace(part, Inner, "").Contains(Of("s")));
        if (other) return null;
        if (Is("^Operator '.+?' could not be applied to operands? of types? (?<a>.+?)"
                + "( and (?<b>.+?))?(?=;|$)")
            || Is("^(Cannot compare unrelated t|T)ypes '(?<a>.+?)' and '(?<b>.+?)' .*"))
        {
            var two = new[] { Of("a"), Of("b") }.Where(t => t != "").ToList();
            if (!two.All(t => Known(t)) || two.Any(t => Either(t, "number | string"))) return null;
            var sums = message[0] != 'C' && two.All(t => Fits(t, "number | string"));
            var nil = sums ? two.Count(Maybe) : 0;
            return nil == 0 ? m.Value : nil > Sure(@"(?!\s*(\.(?!\.)|[:[({]))") ? Nil : null;
        }

        if (Is("^Value of type '(?<a>.+?)' could be nil")) // a function may be given a value later
        {
            var sure = Sure(@"([.:]\w+|\[[^][]*])?$") > 0;
            return Known(Of("a")) && !Of("a").Contains("->") && !sure ? Nil : null;
        }

        if (Is("^Cannot call a value of type (?<a>.+)$"))
        {
            var guess = Of("a") == "boolean" || part.EndsWith(']'); // of a list that has names too
            return !Known(Of("a")) || guess ? null : Maybe(Of("a")) ? Nil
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
            var called = Regex.Match(part, @"^\w+").Value;
            var known = file.Globals.Any(g => g.Line == found.Line && g.Name == called)
                || file.Bound.GetValueOrDefault(called)?.StartsWith('@') == true;
            return known ? Of("a") : null;
        }

        return found.Code == Syntax || Is(Certain) ? message : null;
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

    // the types of several values
    private static string[] Values(string types) => Regex.Split(types, @", (?![^<(]*[>)])");

    // whether each of these is as it is due, and what is missing may be nil
    private bool Enough(string given, string due) =>
        Values(due).Skip(Values(given).Length).All(Maybe)
        && Values(given).Zip(Values(due)).All(v => Fits(v.First, v.Second));

    // One of two kinds, of which one is right here: it may well be that, as in { "hfoo", 5 }.
    private bool Either(string type, string those) =>
        Parts(type) is { Count: > 1 } parts && parts.Any(p => Fits(p, those));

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
