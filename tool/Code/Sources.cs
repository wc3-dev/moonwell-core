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
        public List<Found> Found = []; // by the checker
        public List<(int Line, string? Text)> Told = []; // what else is wrong with it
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

    // The fields and types that the map's files write. What is told of one rests on those of all.
    private HashSet<string> _fields = [], _types = [];
    private string _judged = "";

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
            foreach (var (taken, use) in Names.Taken(Text(list) ?? ""))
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
            catch (Exception e) when (e is IOException or UnauthorizedAccessException)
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

    /// <summary>
    /// Reads what is new or has changed. Says whether anything has that the open map has not got.
    /// </summary>
    public bool Look()
    {
        _unseen = [.. _all.Keys];
        var taken = string.Join(' ', _taken);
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
            (source.Text, source.Wrong) = (text, null);
            try
            {
                source.Read = Luau.Read(source.File, text, source.File == "code/main.luau");
            }
            catch (Exception e)
            {
                source.Wrong = e as Problem ?? new CodeError(source.File, 1, $"can't be read: {e}");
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

        return _waiting.Count > 0 || taken != string.Join(' ', _taken);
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
        var main = _all.ContainsKey("code/main.luau") ? null
            : "there is no code/main.luau, which plays when the map starts";
        if ((main ?? _clash) is { } told) return [told];
        Finish();
        Check();
        if (Task.WaitAny([_late!], milliseconds) == 0) Finish();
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
        var late = _late;
        _late = null; // also if it has failed
        if (late != null) Keep(_users, late);
    }

    // Notes what is wrong with these files, by the names they use and by the checker. Or with all,
    // if they are to be judged in another way than before.
    private void Keep(List<Source> files, Task<List<Found>> answer)
    {
        var found = answer.GetAwaiter().GetResult().ToLookup(f => f.Module);
        files.ForEach(s => s.Found = [.. found[s.Module]]);
        var all = _all.Values.Where(s => s.Read != null).ToList();
        _fields = [.. all.Where(s => s.Map).SelectMany(s => s.Read!.Fields)];
        _types = [.. all.Where(s => s.Map).SelectMany(s => s.Read!.Declares)
            .Select(d => Regex.Match(d, @"^(?:export )?type (\w+)").Groups[1].Value)];
        var judged = $"{string.Join(' ', _fields.Concat(_types))} {string.Join(' ', _taken)}";
        if (_judged != judged) files = all;
        _judged = judged;
        files.ForEach(s => s.Told = Judge(s));
    }

    private List<(int Line, string? Text)> Judge(Source source)
    {
        var read = source.Read!;
        var told = read.Globals.Select(u => (u.Line, Text: Told(source, u)))
            .Concat(read.Lone.Select(l => (l.Line, Text: Lone(source, l.Called))))
            .Where(t => source.Map && t.Text != null).ToList();
        var lines = source.Text.Split('\n');
        var known = told.Select(t => t.Line).ToHashSet();
        return [.. told, .. source.Found.Select(f => (f.Line, Text: _words!.Say(
                f, read, lines.ElementAtOrDefault(f.Line - 1) ?? "", _types, _fields)))
            .Where(t => t.Text?.StartsWith("there is no ") == false
                || (t.Text != null && !known.Contains(t.Line)))];
    }

    /// <summary>Reads and checks code that is in no file: a value, or a few lines.</summary>
    public (string Lua, List<string> Problems) Try(string code)
    {
        var source = new Source("do", "", "do", true);
        try
        {
            source.Text = $"return select(1, {code}\n)"; // so that an error in it has a line
            source.Read = Luau.Read("do", source.Text, true);
        }
        catch (CodeError)
        {
            source.Text = code;
            source.Read = Luau.Read("do", code, true);
        }

        if (_checker != null)
        {
            var found = _checker.Check(["do"], [new Module("do", source.Read.Shown, "map")]);
            source.Found = found.GetAwaiter().GetResult();
            _fields.UnionWith(source.Read.Fields);
        }

        return (source.Read.Lua, [.. Judge(source).Select(t => t.Text!).Distinct()]);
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

        int Uses(string name) =>
            source.Read!.Globals.Count(g => g.Line == use.Line && g.Name == name);
        var makes = use.Name == "object" && (scene || source.File == "code/main.luau")
            && Uses("object") > Uses("object.open");
        return !makes ? null
            : "object data belongs in another file of code/: a map has its data before it plays";
    }

    // What to say of a call whose result is lost although it does nothing by itself.
    private string? Lone(Source source, string called)
    {
        var first = called.Split('.')[0];
        var whole = source.Read!.Bound.TryGetValue(first, out var to)
            ? to + called[first.Length..] : called;
        var dot = whole.LastIndexOf('.');
        var module = to != null && dot > 0 ? whole[..dot] : null; // else a table of the file's own
        var from = to == null && dot < 0 ? source
            : _all.Values.FirstOrDefault(s => s.Module == module);
        var call = called is "each" or "during" ? ":run(name, body)"
            : from?.Read?.Events.Contains(whole[(dot + 1)..]) == true
                ? ":on(body), :wait() or :ends()" : null;
        return call == null ? null : $"{called}() does nothing by itself: call {call} on it";
    }

    // Asks for the files that have changed, and then for those that use them.
    private void Check()
    {
        var declares = _all.Values
            .Where(s => s.File.StartsWith("core/") && s.File != "core/start.luau")
            .SelectMany(s => s.Read!.Declares).ToList();
        var (define, map) = (new List<Definition>(),
            names.ForMap(declares.Concat(Scenes), project.Script));
        if (_defined != map.Text || _checker!.Ended)
        {
            _checker?.Dispose(); // it can't forget a name
            _checker = new Checker(AppContext.BaseDirectory);
            _unchecked.UnionWith(_all.Keys);
            _words = new Words(map.Text, project.Modules);
            define.Add(map);
            if (project.OwnCore) define.Add(names.ForCore(declares));
        }

        var ours = _all.Values.Where(s => s.Map || project.OwnCore).ToList();
        var changed = ours.Where(s => _unchecked.Contains(s.File)).ToList();
        var gone = _gone.Except(ours.Select(s => s.Module)).ToList();
        var set = changed.Select(s => new Module(s.Module, s.Read!.Shown, s.Map ? "map" : "core"));
        Keep(changed, _checker.Check(changed.Select(s => s.Module), set, gone, define));
        _defined = map.Text; // not before it has answered: else it is all asked again
        _unchecked.Clear();
        _gone.Clear();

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

    public void Dispose() => _checker?.Dispose();
}
