using System.Text.RegularExpressions;

namespace Mw.Code;

/// <summary>
/// The Luau files of the core, the tool, a map and the modules that it requires: read, checked and
/// turned into Lua. A look reads only what has changed since the last one.
/// </summary>
public sealed class Sources(Project project, Names names) : IDisposable
{
    private sealed class Source(string file, string path, string module, bool map)
    {
        public readonly string File = file, Path = path, Module = module;
        public readonly bool Map = map;
        public DateTime Time;
        public string Text = "";
        public LuaFile? Read;
        public Problem? Wrong; // it can't be read
        public List<(int Line, string Text)> Told = []; // what else is wrong with it
    }

    // what the tool gives to scenes, beside the core's names
    private static readonly string[] Scenes =
    [
        "declare function scene(name: string, body: () -> ()): ()",
        "declare function check(what: string, holds: any, saw: any): ()",
        "declare function errors(): {string}",
    ];

    private readonly SortedDictionary<string, Source> _all = new(StringComparer.Ordinal);
    private HashSet<string> _unseen = []; // files known from before that this look has not found
    private HashSet<string> _waiting = []; // changed since Take
    private HashSet<string> _given = []; // by Take, since the map was opened
    private readonly HashSet<string> _unchecked = []; // changed since Problems
    private readonly List<string> _gone = []; // files that the checker still knows
    private Checker? _checker;
    private Task<List<Found>>? _late; // the checker's answer about the files that use changed ones
    private List<Source> _users = []; // those files
    private Words? _words;
    private string _defined = "";

    /// <summary>Every file as Lua, by its name: <c>code/main.luau</c>.</summary>
    public IEnumerable<(string File, string Lua)> Lua =>
        _all.Values.Select(s => (s.File, s.Read?.Lua ?? ""));

    // What the modules in use have taken over from the game, with the module and what to use.
    private readonly Dictionary<string, (string Module, string Use)> _taken = [];
    private string? _clash; // two that have taken over the same

    // The checker knows a map's code by the name that `require` takes. The modules come last, since
    // they are known once the files that require them are read, each by one of those before it.
    private IEnumerable<Source> Found()
    {
        IEnumerable<Source> In(string folder, string file, string module, bool map) =>
            Project.Files(folder, "*.luau").Select(
                f => new Source(file + f.Name, f.Path, module + f.Name[..^".luau".Length], map));
        var ours = In(project.Core, "core/", "core/", false)
            .Concat(In(Path.Combine(AppContext.BaseDirectory, "lua"), "tool/", "tool/", false))
            .Concat(In(Path.Combine(project.Folder, "code"), "code/", "", true))
            .Concat(In(Path.Combine(project.Folder, "scenes"), "scenes/", "scenes:", true));
        foreach (var source in ours) yield return source;
        _taken.Clear();
        _clash = null;
        var brought = new HashSet<string>();
        while (Next() is { } name)
        {
            // Windows would take @Units for @units too, and a map would have both
            if (!Project.Folders(project.Modules).Contains(name[1..])) continue;
            var folder = Path.Combine(project.Modules, name[1..]);
            foreach (var source in In(folder, name + "/", name + "/", true))
            {
                yield return source.Module != name + "/init" ? source
                    : new Source(source.File, source.Path, name, true);
            }

            var list = Path.Combine(folder, "instead.txt");
            if (!File.Exists(list)) continue;
            foreach (var (taken, use) in Names.Taken(Project.Text(list)))
            {
                if (_taken.TryAdd(taken, (name, use))) continue;
                _clash = $"{_taken[taken].Module} and {name} both take over {taken}: "
                    + "a map can have one of them";
            }
        }

        string? Next() => _all.Values.Where(s => !_unseen.Contains(s.File))
            .SelectMany(s => s.Read?.Requires ?? []).Where(r => r.StartsWith('@'))
            .Select(r => r.Split('/')[0]).FirstOrDefault(brought.Add);
    }

    // While an editor saves a file, it is locked or empty for a moment.
    private static string? Text(string path)
    {
        for (var tries = 0; tries < 100; tries++)
        {
            try
            {
                var text = Project.Text(path);
                if (text != "" || tries == 10 || !New(File.GetLastWriteTimeUtc(path))) return text;
            }
            catch (IOException)
            {
                // it is tried again
            }

            Thread.Sleep(10);
        }

        return null; // it is gone again
    }

    // whether a file was written so lately that it can change again without another time
    private static bool New(DateTime written) =>
        DateTime.UtcNow - written < TimeSpan.FromSeconds(1);

    /// <summary>Reads what is new or has changed. Says whether anything has.</summary>
    public bool Look()
    {
        _unseen = [.. _all.Keys];
        var changed = false;
        foreach (var found in Found())
        {
            var time = File.GetLastWriteTimeUtc(found.Path);
            var known = _all.TryGetValue(found.File, out var source);
            var text = known && source!.Time == time ? source.Text : Text(found.Path);
            if (text == null) continue;
            _unseen.Remove(found.File);
            source ??= found;
            source.Time = New(time) ? default : time;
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

        foreach (var file in _unseen)
        {
            _gone.Add(_all[file].Module);
            _all.Remove(file);
            _waiting.Add(file);
            _unchecked.Add(file);
        }

        return changed || _unseen.Count > 0;
    }

    /// <summary>
    /// The Lua of what has changed since the last time, or since the map was opened. Null: the file
    /// is gone.
    /// </summary>
    public Dictionary<string, string?> Take(bool all = false)
    {
        if (all) _waiting.UnionWith(_given);
        var taken = _waiting.ToDictionary(f => f, f => _all.GetValueOrDefault(f)?.Read!.Lua);
        _given.UnionWith(_waiting);
        _waiting.Clear();
        return taken;
    }

    /// <summary>Notes that a map is opened with all files as they are now.</summary>
    public void Opened() => (_waiting, _given) = ([], []);

    /// <summary>
    /// What is wrong with the files, as file:line: message. In a very large map it can take seconds
    /// to check all files that use a changed one. What is not known after some milliseconds is left
    /// for <see cref="Late"/>.
    /// </summary>
    public List<string> Problems(int milliseconds = Timeout.Infinite)
    {
        var wrong = _all.Values.Where(s => s.Wrong != null).Select(s => s.Wrong!.Message).ToList();
        if (wrong.Count > 0) return wrong; // the types of a file that can't be read say nothing
        if (!_all.ContainsKey("code/main.luau"))
        {
            return ["there is no code/main.luau, which plays when the map starts"];
        }

        if (_clash != null) return [_clash];
        Finish();
        Check();
        if (_late!.Wait(milliseconds)) Finish();
        return [.. _all.Values.SelectMany(Told)];
    }

    /// <summary>What the checker has found since <see cref="Problems"/> gave its answer.</summary>
    public List<string> Late()
    {
        if (_late is not { IsCompleted: true }) return [];
        Finish();
        return [.. _users.SelectMany(Told)];
    }

    private static IEnumerable<string> Told(Source source) => source.Told.Distinct()
        .OrderBy(t => t.Line).Select(t => $"{source.File}:{t.Line}: {t.Text}");

    private void Finish()
    {
        if (_late != null) Keep(_users, _late);
        _late = null;
    }

    // Notes what is wrong with these files, by the names they use and by the checker.
    private void Keep(List<Source> files, Task<List<Found>> answer)
    {
        var all = answer.GetAwaiter().GetResult().ToLookup(f => f.Module);
        foreach (var source in files)
        {
            source.Told.Clear();
            foreach (var use in source.Map ? source.Read!.Globals : [])
            {
                if (Told(source, use) is { } text) source.Told.Add((use.Line, text));
            }

            if (source.Map) source.Told.AddRange(Lone(source));

            var lines = source.Told.Select(t => t.Line).ToHashSet();
            source.Told.AddRange(Say(source, all[source.Module])
                .Where(t => !lines.Contains(t.Line) || !t.Text.StartsWith("there is no ")));
        }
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

        var told = source.Read.Globals.Select(use => Told(source, use)).OfType<string>()
            .Concat(Lone(source).Select(l => l.Text)).ToList();
        if (_checker != null && told.Count == 0)
        {
            var found = _checker.Check(["do"], [new Module("do", source.Read.Shown, "map")]);
            told.AddRange(Say(source, found.GetAwaiter().GetResult()).Select(t => t.Text));
        }

        return (source.Read.Lua, told);
    }

    private string? Told(Source source, Use use)
    {
        if (use.Written) return $"{use.Name} is not known here: write `local {use.Name}`";
        if (names.Missing(use.Name) is { } missing) return missing;
        if (_taken.TryGetValue(use.Name, out var by) && !source.File.StartsWith(by.Module + "/"))
        {
            return $"{use.Name} is {by.Module}'s: use {by.Use}";
        }

        var scene = source.File.StartsWith("scenes/");
        if (use.Name is "scene" or "check" or "errors")
        {
            return scene ? null : $"{use.Name} is only for the files in scenes/";
        }

        var late = use.Name == "object" && (scene || source.File == "code/main.luau");
        var makes = late && Regex.IsMatch(
            source.Text.Split('\n')[use.Line - 1], @"\bobject\b(?!\.open\b)");
        return !makes ? null
            : "object data belongs in another file of code/: a map has its data before it plays";
    }

    // What to say of a call whose result is lost although it does nothing by itself.
    private string? Lone(Source source, string called)
    {
        var whole = source.Read!.Bound.GetValueOrDefault(called.Split('.')[0]) is { } to
            ? to + called[called.Split('.')[0].Length..] : called;
        var (module, name) = whole.LastIndexOf('.') is var dot and > 0
            ? (whole[..dot], whole[(dot + 1)..]) : (source.Module, whole);
        var from = _all.Values.FirstOrDefault(s => s.Module == module) ?? source;
        var call = called is "each" or "during" ? ":run(name, body)"
            : from.Read?.Events.Contains(name) == true ? ":on(body), :wait() or :ends()" : null;
        return call == null ? null : $"{called}() does nothing by itself: call {call} on it";
    }

    private IEnumerable<(int Line, string Text)> Lone(Source source) => source.Read!.Lone
        .Select(l => (l.Line, Text: Lone(source, l.Called)!)).Where(l => l.Text != null);

    // Asks for the files that have changed, and then for those that use them.
    private void Check()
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
            _words = new Words(map.Text, project.Modules);
            define.Add(map);
            if (project.OwnCore) define.Add(names.ForCore(declares));
        }

        var ours = _all.Values.Where(s => s.Map || project.OwnCore).ToList();
        var changed = ours.Where(s => _unchecked.Contains(s.File)).ToList();
        var gone = _gone.Except(ours.Select(s => s.Module)).ToList();
        _unchecked.Clear();
        _gone.Clear();
        var set = changed.Select(s => new Module(s.Module, s.Read!.Shown, s.Map ? "map" : "core"));
        Keep(changed, _checker!.Check(changed.Select(s => s.Module), set, gone, define));

        var about = changed.Select(s => s.Module).Concat(gone).ToHashSet();
        _users = [];
        for (var i = -1; i < _users.Count; i++) // and those that use these, and so on
        {
            if (i >= 0) about = [_users[i].Module];
            _users.AddRange(ours.Except(changed).Except(_users)
                .Where(s => s.Read!.Requires.Any(about.Contains)).ToList());
        }

        _late = _checker.Check(_users.Select(s => s.Module));
    }

    // Puts what the checker has found in a file into words, those that are to be told.
    private IEnumerable<(int Line, string Text)> Say(Source source, IEnumerable<Found> found)
    {
        var map = _all.Values.Where(s => s.Map && s.Read != null).Append(source).ToList();
        var fields = map.SelectMany(s => s.Read!.Fields).ToHashSet();
        var types = map.SelectMany(s => s.Read!.Declares)
            .Select(d => Regex.Match(d, @"^(?:export )?type (\w+)").Groups[1].Value).ToHashSet();
        var lines = source.Text.Split('\n');
        foreach (var f in found)
        {
            var line = lines.ElementAtOrDefault(f.Line - 1) ?? "";
            var text = _words!.Say(f, source.Read!, line, types, fields);
            if (text != null) yield return (f.Line, text);
        }
    }

    public void Dispose() => _checker?.Dispose();
}
