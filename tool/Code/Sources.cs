using System.Text.RegularExpressions;

namespace Mw.Code;

/// <summary>
/// The Luau files of the core, the tool and a map: read, checked and turned into Lua. A look reads
/// only what has changed since the last one.
/// </summary>
public sealed partial class Sources(Project project, Names names) : IDisposable
{
    private sealed class Source(string file, string path, string module, bool map)
    {
        public readonly string File = file, Path = path, Module = module;
        public readonly bool Map = map;
        public DateTime Time;
        public string Text = "";
        public LuaFile? Read;
        public Problem? Wrong;
    }

    // what the tool gives to scenes, beside the core's names
    private static readonly string[] Scenes =
    [
        "declare function scene(name: string, body: () -> ()): ()",
        "declare function check(what: string, holds: any, saw: any): ()",
        "declare function errors(): {string}",
    ];

    private readonly SortedDictionary<string, Source> _all = new(StringComparer.Ordinal);
    private readonly HashSet<string> _waiting = []; // changed since Take
    private readonly HashSet<string> _unchecked = []; // changed since Problems
    private readonly List<string> _gone = []; // files that the checker still knows
    private Checker? _checker;
    private string _defined = "";
    private List<string> _known = [];

    /// <summary>Every file as Lua, by its name: <c>code/main.luau</c>.</summary>
    public IEnumerable<(string File, string Lua)> Lua => _all.Values.Select(s => (s.File, s.Read?.Lua ?? ""));

    private IEnumerable<Source> Found()
    {
        static string Bare(string name) => name[..^".luau".Length];
        foreach (var (name, path) in Project.Files(project.Core, "*.luau"))
        {
            yield return new Source("core/" + name, path, "core/" + Bare(name), false);
        }

        foreach (var (name, path) in Project.Files(Path.Combine(AppContext.BaseDirectory, "lua"), "*.luau"))
        {
            yield return new Source("tool/" + name, path, "tool/" + Bare(name), false);
        }

        foreach (var (name, path) in Project.Files(Path.Combine(project.Folder, "code"), "*.luau"))
        {
            yield return new Source("code/" + name, path, Bare(name), true);
        }

        foreach (var (name, path) in Project.Files(Path.Combine(project.Folder, "scenes"), "*.luau"))
        {
            yield return new Source("scenes/" + name, path, "scenes:" + Bare(name), true);
        }
    }

    /// <summary>Reads what is new or has changed. Says whether anything has.</summary>
    public bool Look()
    {
        var gone = _all.Keys.ToHashSet();
        var before = _waiting.Count;
        var changed = false;
        foreach (var found in Found())
        {
            gone.Remove(found.File);
            var time = File.GetLastWriteTimeUtc(found.Path);
            if (_all.TryGetValue(found.File, out var source) && source.Time == time) continue;
            var text = File.ReadAllText(found.Path).Replace("\r", "");
            source ??= found;
            source.Time = time;
            if (source.Text == text && source.Text != "") continue;
            _all[source.File] = source;
            (source.Text, source.Wrong, changed) = (text, null, true);
            try
            {
                source.Read = Luau.Read(source.File, text, source.File == "code/main.luau");
            }
            catch (Problem problem)
            {
                source.Wrong = problem;
            }

            _waiting.Add(source.File);
            _unchecked.Add(source.File);
        }

        foreach (var file in gone)
        {
            _gone.Add(_all[file].Module);
            _all.Remove(file);
            _waiting.Add(file);
            _unchecked.Add(file);
        }

        return changed || gone.Count > 0;
    }

    /// <summary>The Lua of what has changed since this was last asked. Null for a file that is gone.</summary>
    public Dictionary<string, string?> Take()
    {
        var taken = _waiting.ToDictionary(f => f, f => _all.GetValueOrDefault(f)?.Read!.Lua);
        _waiting.Clear();
        return taken;
    }

    /// <summary>What is wrong with the files, as file:line: message.</summary>
    public List<string> Problems()
    {
        var wrong = _all.Values.Where(s => s.Wrong != null).Select(s => s.Wrong!.Message).ToList();
        if (wrong.Count > 0) return wrong; // the types of a file that can't be read say nothing
        if (!_all.ContainsKey("code/main.luau")) return ["there is no code/main.luau, which plays when the map starts"];
        var told = new List<(string File, int Line, string Text)>();
        foreach (var source in _all.Values.Where(s => s.Map))
        {
            foreach (var use in source.Read!.Globals)
            {
                if (Told(source, use) is { } text) told.Add((source.File, use.Line, text));
            }
        }

        var lines = told.Select(t => (t.File, t.Line)).ToHashSet();
        foreach (var found in Check())
        {
            var source = _all.Values.First(s => s.Module == found.Module);
            var text = Say(source, found);
            if (!lines.Contains((source.File, found.Line)) || !text.StartsWith("there is no ")) told.Add((source.File, found.Line, text));
        }

        return told.Distinct().OrderBy(t => t.File, StringComparer.Ordinal).ThenBy(t => t.Line)
            .Select(t => $"{t.File}:{t.Line}: {t.Text}").ToList();
    }

    /// <summary>Reads and checks code that is in no file: a value, or a few lines.</summary>
    public (string Lua, List<string> Problems) Try(string code)
    {
        var source = new Source("do", "", "do", true);
        try
        {
            source.Text = $"return select(1, {code})"; // so that an error in it has a line
            source.Read = Luau.Read("do", source.Text, true);
        }
        catch (CodeError)
        {
            source.Text = code;
            source.Read = Luau.Read("do", code, true);
        }

        var told = source.Read.Globals.Select(use => Told(source, use)).OfType<string>().ToList();
        if (_checker != null && told.Count == 0)
        {
            var found = _checker.Check(["do"], [new Module("do", source.Text, "map")]);
            told.AddRange(found.Where(f => f.Module == "do").Select(f => Say(source, f)));
        }

        return (source.Read.Lua, told);
    }

    private string? Told(Source source, Use use)
    {
        if (use.Written) return $"{use.Name} is not known here: write `local {use.Name}`";
        if (names.Missing(use.Name) is { } missing) return missing;
        var scene = source.File.StartsWith("scenes/");
        if (use.Name is "scene" or "check" or "errors")
        {
            return scene ? null : $"{use.Name} is only for the files in scenes/";
        }

        return (scene || source.File == "code/main.luau") && names.Makes(use.Name)
            ? $"{use.Name} belongs in a file of its own in code/: the map has its data before it plays" : null;
    }

    private List<Found> Check()
    {
        var declares = _all.Values.Where(s => s.File.StartsWith("core/") && s.File != "core/start.luau")
            .SelectMany(s => s.Read!.Declares).ToList();
        var define = new List<Definition>();
        if (_defined != string.Join('\n', declares))
        {
            _checker?.Dispose(); // it can't forget a name
            _checker = new Checker(AppContext.BaseDirectory);
            _defined = string.Join('\n', declares);
            _unchecked.UnionWith(_all.Keys);
            var map = names.ForMap(declares.Concat(Scenes), project.Script);
            _known = [.. Declared().Matches(map.Text).Select(m => m.Groups[1].Value)];
            define.Add(map);
            if (project.OwnCore) define.Add(names.ForCore(declares));
        }

        var ours = _all.Values.Where(s => s.Map || project.OwnCore).ToList();
        var set = ours.Where(s => _unchecked.Contains(s.File))
            .Select(s => new Module(s.Module, s.Text, s.Map ? "map" : "core")).ToList();
        var gone = _gone.Except(ours.Select(s => s.Module)).ToList();
        _unchecked.Clear();
        _gone.Clear();
        return _checker!.Check(ours.Select(s => s.Module), set, gone, define);
    }

    [GeneratedRegex(@"^declare (?:function )?(\w+)", RegexOptions.Multiline)]
    private static partial Regex Declared();

    // the checker's words, or ours where those would not help
    private string Say(Source source, Found found)
    {
        var text = string.Join(' ', found.Message.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
        var line = source.Text.Split('\n').ElementAtOrDefault(found.Line - 1) ?? "";
        if (Regex.Match(text, "^Unknown global '(\\w+)'") is { Success: true } unknown)
        {
            var name = unknown.Groups[1].Value;
            var like = Names.Like(name, _known);
            return $"there is no {name}" + (like == null ? "" : $": did you mean {like}?");
        }

        if (text.StartsWith("Unknown require"))
        {
            var file = Regex.Match(line, "require *\\(? *[\"'`]([^\"'`]*)").Groups[1].Value;
            return $"there is no code/{file}.luau";
        }

        text = Regex.Replace(text, "; there is no corresponding overload for __\\w+", "");
        return !Regex.IsMatch(text, @"\bunknown\b") ? text
            : $"{text}. The checker can't tell what one of them is: write its type, as in function(who: unit)";
    }

    public void Dispose() => _checker?.Dispose();
}
