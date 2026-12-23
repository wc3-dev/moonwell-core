using System.Diagnostics;
using Mw.Code;
using Mw.Game;

namespace Mw;

/// <summary>A map that is worked on: its files, checked at each look, and the game it is open in.</summary>
public sealed class Session : IDisposable
{
    private readonly Project _project;
    private readonly Names _names = new(AppContext.BaseDirectory);
    private readonly Sources _sources;
    private readonly Build _build;
    private readonly HashSet<string> _told = []; // what has been said of new units and the like
    private Warcraft? _game;
    private Twin? _twin;

    public Session(Project project, Action<string> say)
    {
        (_project, Say) = (project, say);
        _sources = new Sources(project, _names);
        _build = new Build(project, _sources, _names);
    }

    /// <summary>Where words for the person go.</summary>
    public Action<string> Say { get; set; }

    /// <summary>Whether the game is still there.</summary>
    public bool Open => _game is { Ended: false };

    private Warcraft Game => Open ? _game! : throw new Problem("the game has closed");

    /// <summary>Reads and checks the files. Tells what is wrong with them.</summary>
    public bool Check()
    {
        _sources.Look();
        var problems = _sources.Problems();
        foreach (var problem in problems.Take(20)) Say(problem);
        if (problems.Count > 20) Say($"and {problems.Count - 20} more");
        return problems.Count == 0;
    }

    /// <summary>Opens the map in a game. <paramref name="main"/> says whether it plays at once.</summary>
    public bool Start(Look look, bool main)
    {
        if (!Check()) return false;
        _game?.Dispose();
        var map = Path.Combine(Path.GetTempPath(), "mw", "map.w3x");
        _build.Write(map, main ? Kind.Played : Kind.Waiting);
        _sources.Take();
        _told.Clear();
        _game = new Warcraft(map, look, Say);
        if (main) Hear();
        return true;
    }

    /// <summary>Writes a map that waits for the tool.</summary>
    public bool Pack(string file)
    {
        if (!Check()) return false;
        _build.Write(file, Kind.Waiting);
        return true;
    }

    /// <summary>Tells what the map has said by itself.</summary>
    public void Hear()
    {
        foreach (var line in Game.Link.Hear()) Tell(line);
    }

    private void Tell(string line)
    {
        if (line != "." && !line.StartsWith('=')) (_twin?.Hears(line) == true ? null : Say)?.Invoke(line);
    }

    // Asks the map and waits for its answer. The map says something every few seconds: one that
    // doesn't has been paused, or is stuck.
    private string Ask(string lua, Func<bool>? enough = null)
    {
        var (link, paused) = (Game.Link, false);
        var id = link.Ask(lua);
        link.Silent.Restart();
        while (true)
        {
            string? answer = null;
            foreach (var line in link.Hear())
            {
                if (line.StartsWith($"={id} ")) answer = line[(line.IndexOf(' ') + 1)..];
                else Tell(line);
            }

            if (answer != null || enough?.Invoke() == true) return answer ?? "";
            var silent = link.Silent.Elapsed.TotalSeconds;
            if (!Open || silent > 40) throw new Problem(Open ? "the game no longer goes on" : "the game has closed");
            if (silent > 12 && !paused)
            {
                paused = true;
                Game.Resume();
            }

            Thread.Sleep(4);
        }
    }

    /// <summary>Plays the map or its scenes as two different players. Says whether both came to the same.</summary>
    public bool Twin(string scenes)
    {
        if (!Check()) return false;
        var map = Path.Combine(Path.GetTempPath(), "mw", "map.w3x");
        _game?.Dispose();
        _build.Write(map, Kind.Waiting);
        _sources.Take();
        var twin = _twin = new Twin();
        foreach (var second in new[] { false, true })
        {
            var look = second ? new Look(true, "reforged", 1280, 720) : new Look(true, "classic", 800, 600);
            Say($"as player {(second ? 2 : 1)}, in {look.Graphics} graphics");
            using (_game = new Warcraft(map, look, Say))
            {
                var answers = second ? "{" + string.Join(", ", twin.Answers.Select(Build.Quote)) + "}" : "nil";
                Ask($"mw.twin($ID, {Build.Quote(scenes)}, 60, {answers})", () => twin.Differs != null);
            }

            twin.Second = true;
        }

        Say(twin.Differs ?? $"the same in all {twin.Looks} looks, two each second");
        return twin.Differs == null && twin.Looks > 0;
    }

    // The Lua that gives the open map the files that have changed.
    private string Changed() => "mw.put {" + string.Join(", ", _sources.Take()
        .Select(f => $"['{f.Key}'] = {(f.Value == null ? "false" : Build.Quote(f.Value))}")) + "} ";

    /// <summary>Plays the map anew if a file has changed. The clock says how long ago that was.</summary>
    public void Play(Stopwatch since)
    {
        if (!_sources.Look()) return;
        if (!Check())
        {
            Say($"not played, seen {since.ElapsedMilliseconds} ms after the save");
            return;
        }

        var took = Ask(Changed() + "mw.play($ID)");
        Say(took.StartsWith("ERROR") ? took : $"playing {since.ElapsedMilliseconds} ms after the save");
        Compare();
    }

    // Units and the like can't change while the game is open. Says so, once for each change.
    private void Compare()
    {
        static string Value(Thing thing) => string.Join(',', thing.Values
            .Where(v => thing.Kind != "spell" || v.Name == "hotkey" || v.Name.StartsWith("fields."))
            .Select(v => $"{v.Name}{v.Rank}={v.Value}").Order(StringComparer.Ordinal));
        var before = _build.Things.ToDictionary(t => t.Id, Value);
        foreach (var thing in _build.Find())
        {
            var now = Value(thing);
            var same = before.TryGetValue(thing.Id, out var was) ? was == now : thing.Kind == "spell" && now == "";
            if (!same && _told.Add(thing.Id + now)) Say($"{thing.Name} has changed: `mw play` opens the game again with it");
        }
    }

    /// <summary>Plays the scenes that hold this text in their name or file. Says whether all went well.</summary>
    public bool Scenes(string which)
    {
        if (!Check()) return false;
        var answer = Ask($"{Changed()} mw.scenes($ID, {Build.Quote(which)})");
        var parts = answer.Split(' ');
        if (parts.Length != 4) throw new Problem(answer);
        Say(parts[0] == "0" ? $"no scene has \"{which}\" in its name or file"
            : $"scenes: {parts[0]}, checks: {parts[2]}, failed: {parts[1]}, in {parts[3]} s");
        return parts[0] != "0" && parts[1] == "0";
    }

    /// <summary>Runs code in the open map and tells what it returns.</summary>
    public bool Do(string code)
    {
        _sources.Look();
        var (lua, problems) = _sources.Try(code);
        foreach (var problem in problems) Say(problem);
        if (problems.Count > 0) return false;
        var answer = Ask($"mw.run($ID, {Build.Quote(lua)})");
        if (answer.StartsWith("OK ")) Say(answer[3..]);
        else if (answer != "stopped") Say(answer);
        return answer.StartsWith("OK ");
    }

    /// <summary>Saves a picture of the open game.</summary>
    public void Picture(string file) => Say(Game.Picture(file));

    /// <summary>Writes the finished map.</summary>
    public string? Finish()
    {
        if (!Check()) return null;
        var file = Path.Combine(_project.Folder, "build", _project.Name + ".w3x");
        _build.Write(file, Kind.Finished);
        return file;
    }

    public void Dispose()
    {
        _game?.Dispose();
        _sources.Dispose();
    }
}
