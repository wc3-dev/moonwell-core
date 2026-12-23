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
    private List<string> _known = [], _fields = [];

    /// <summary>Every file as Lua, by its name: <c>code/main.luau</c>.</summary>
    public IEnumerable<(string File, string Lua)> Lua =>
        _all.Values.Select(s => (s.File, s.Read?.Lua ?? ""));

    // The checker knows a map's code by the name that `require` takes.
    private IEnumerable<Source> Found()
    {
        IEnumerable<Source> In(string folder, string file, string module, bool map) =>
            Project.Files(folder, "*.luau").Select(
                f => new Source(file + f.Name, f.Path, module + f.Name[..^".luau".Length], map));
        return In(project.Core, "core/", "core/", false)
            .Concat(In(Path.Combine(AppContext.BaseDirectory, "lua"), "tool/", "tool/", false))
            .Concat(In(Path.Combine(project.Folder, "code"), "code/", "", true))
            .Concat(In(Path.Combine(project.Folder, "scenes"), "scenes/", "scenes:", true));
    }

    // An editor may hold a file for a moment after it has saved it.
    private static string? Text(string path)
    {
        for (var tries = 0; tries < 100; tries++)
        {
            try
            {
                return File.ReadAllText(path).Replace("\r", "");
            }
            catch (IOException)
            {
                Thread.Sleep(10);
            }
        }

        return null; // it is gone again
    }

    /// <summary>Reads what is new or has changed. Says whether anything has.</summary>
    public bool Look()
    {
        var gone = _all.Keys.ToHashSet();
        var changed = false;
        foreach (var found in Found())
        {
            var time = File.GetLastWriteTimeUtc(found.Path);
            var known = _all.TryGetValue(found.File, out var source);
            var text = known && source!.Time == time ? source.Text : Text(found.Path);
            if (text == null) continue;
            gone.Remove(found.File);
            source ??= found;
            source.Time = time;
            if (known && source.Text == text) continue;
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

    /// <summary>The Lua of what has changed since the last time. Null: the file is gone.</summary>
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
        if (!_all.ContainsKey("code/main.luau"))
        {
            return ["there is no code/main.luau, which plays when the map starts"];
        }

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
            var known = lines.Contains((source.File, found.Line));
            if (Say(source, found) is not { } text) continue;
            if (known && text.StartsWith("there is no ")) continue;
            told.Add((source.File, found.Line, text));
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
            told.AddRange(found.Where(f => f.Module == "do").Select(f => Say(source, f))
                .OfType<string>());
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

        var late = scene || source.File == "code/main.luau";
        return !late || !names.Makes(use.Name) ? null
            : $"{use.Name} belongs in another file of code/: a map has its data before it plays";
    }

    private List<Found> Check()
    {
        var declares = _all.Values
            .Where(s => s.File.StartsWith("core/") && s.File != "core/start.luau")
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
            var types = map.Text.Split('\n').Where(l => !l.StartsWith("declare "));
            _fields = [.. types.SelectMany(l => Named().Matches(l)).Select(m => m.Value)];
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

    [GeneratedRegex(@"\b\w+(?=: )")]
    private static partial Regex Named();

    // So the checker says that it can't tell a type. That is no mistake of the map's.
    [GeneratedRegex("""
        'unknown'|^Operator\ .*(\bunknown\b|\ where\ t1)|^Property\ .*unknown.*\ is\ read-only|\{-
        |\b(add|sub|mul|div|idiv|mod|pow|unm|concat|len|lt|le|eq)<|[Cc]onsider\ (adding|annotating)
        |exactly\ `[^`]*`,\ but\ got\ `nil`
        """, RegexOptions.IgnorePatternWhitespace)]
    private static partial Regex Unsure();

    // the checker's words, or ours where those would not help, or nothing where they are wrong
    private string? Say(Source source, Found found)
    {
        var text = Regex.Replace(found.Message.Trim(), @"\s+", " ");
        if (Unsure().IsMatch(text)) return null;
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

        var place = (found.Line, found.Column);
        if (text.StartsWith("Expected this") && source.Read!.Returns.Contains(place)) return null;
        if (text.StartsWith("Expected this to be unreachable"))
        {
            var before = line[..Math.Min(found.Column, line.Length)];
            var field = Regex.Match(before, @"(\w+)\s*=\s*$").Groups[1].Value;
            var like = Names.Like(field, _fields);
            return $"there is no field {field}" + (like == null ? "" : $": did you mean {like}?");
        }

        return Regex.Replace(text, "; there is no corresponding overload for __\\w+", "");
    }

    public void Dispose() => _checker?.Dispose();
}
