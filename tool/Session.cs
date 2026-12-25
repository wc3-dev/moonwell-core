using System.Diagnostics;
using Mw.Code;
using Mw.Game;

namespace Mw;

/// <summary>A map that is worked on: its files, checked at each look, and the open game.</summary>
public sealed class Session : IDisposable
{
    public const string Reopen = " has changed: `mw play` opens the game again with it";
    private const string Lost = "a saved game was loaded before it answered";

    private readonly Project _project;
    private readonly Names _names = new(AppContext.BaseDirectory);
    private readonly Sources _sources;
    private readonly Build _build;
    private HashSet<string> _told = []; // what has been said of new units and the like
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

    /// <summary>What to do meanwhile, as long as another game is open.</summary>
    public Action<string>? Waits { get; set; }

    /// <summary>Whether the game is still there.</summary>
    public bool Open => _game is { Ended: false };

    private Warcraft Game => Open ? _game! : throw new Problem("the game has closed");

    // Reads and checks the files. Tells what is wrong with them.
    private bool Check(int milliseconds = Timeout.Infinite)
    {
        _sources.Look();
        return Well(_sources.Problems(milliseconds));
    }

    private bool Well(List<string> problems)
    {
        foreach (var problem in problems.Take(20)) Say(problem);
        if (problems.Count > 20) Say($"and {problems.Count - 20} more");
        return problems.Count == 0;
    }

    /// <summary>Opens the map in a game. <paramref name="main"/>: it plays at once.</summary>
    public bool Start(Look look, bool main)
    {
        if (!Check()) return false;
        if (Open) _build.Try(); // it is not closed for one that can't be
        _game?.Dispose();
        _sources.Opened();
        _told = [];
        _game = new Warcraft(
            f => _build.Write(f, main ? Kind.Played : Kind.Waiting), look, Say, Waits);
        if (!main) return true;
        Say($"open after {_game.Seconds:0} s: a save plays the map again");
        Hear();
        return true;
    }

    /// <summary>Writes the finished map, or into a file of another name one that waits.</summary>
    public bool Write(string? waiting = null)
    {
        if (!Check()) return false;
        var name = string.Concat(_project.Name.Split(Path.GetInvalidFileNameChars()));
        var file = waiting ?? Path.Combine(_project.Folder, "build", name + ".w3x");
        _build.Write(file, waiting == null ? Kind.Finished : Kind.Waiting);
        Say(file);
        return true;
    }

    /// <summary>Tells what the map has said by itself, and what was found after a save.</summary>
    public void Hear()
    {
        Game.Link.Hear().ForEach(Tell);
        if (!Well(_sources.Late())) Say("played all the same: checking took too long to wait for");
    }

    private void Tell(string line)
    {
        if (line is ['\u0001', .. var own]) _twin?.Hears(own); // the tool's, not the map's
        else Say(line);
    }

    // Asks the map and waits for its answer, or until it is enough. The map says something every
    // few seconds: one that doesn't has been paused, or is stuck.
    private string Ask(string lua, Func<bool>? enough = null)
    {
        var (link, paused) = (Game.Link, 0);
        var id = link.Ask(lua);
        link.Silent.Restart();
        while (true)
        {
            string? answer = null;
            foreach (var line in link.Hear())
            {
                var ours = $"\u0001{id} ";
                if (line.StartsWith(ours)) answer = line[ours.Length..].Replace('\u0001', '\n');
                else Tell(line);
            }

            if (answer != null || enough?.Invoke() == true) return answer ?? "";
            if (link.Lost(id)) return Lost;
            var silent = link.Silent.Elapsed.TotalSeconds;
            if (Open && silent > 40) throw new Problem("the game no longer goes on");
            var pause = (int)silent / 12; // a game that still loads a save is deaf: so once more
            if (pause > paused) Game.Resume();
            paused = pause;
            Thread.Sleep(4);
            _ = Game; // tells when it has closed
        }
    }

    // The Lua that gives the open map the files that have changed.
    private string Changed()
    {
        var files = _sources.Take(Game.Link.Loaded).Select(
            f => $"['{Build.Name(f.Key)}'] = {(f.Value == null ? "false" : Build.Quote(f.Value))}");
        Game.Link.Loaded = false;
        return $"mw.put {{{string.Join(", ", files)}}} ";
    }

    /// <summary>Plays the map anew if a file has changed, so long after that.</summary>
    public void Play(Stopwatch since)
    {
        if (!_sources.Look()) return;
        if (!Check(150))
        {
            Say($"not played, seen {since.ElapsedMilliseconds} ms after the save");
            return;
        }

        string took;
        do took = Ask(Changed() + "mw.play(ID)"); while (took == Lost);
        var ms = since.ElapsedMilliseconds;
        Say(took.StartsWith("ERROR") ? took : $"playing {ms} ms after the save");
        Compare();
    }

    // Units and the like can't change while the game is open. Says so, once for each change.
    private void Compare()
    {
        static string Value(Thing thing) => string.Join(',', thing.Values
            .Where(v => thing.Fixed?.Contains(v.Name) != false)
            .Select(v => $"{v.Name}{v.Rank}={v.Value}").Order(StringComparer.Ordinal));
        var (told, now) = (_told, new HashSet<string>());
        void Tell(string what, string message)
        {
            now.Add(what);
            if (!told.Contains(what)) Say(message);
        }

        try
        {
            var before = _build.Things.ToDictionary(t => t.Id);
            foreach (var thing in _build.Find())
            {
                var (value, known) = (Value(thing), before.Remove(thing.Id, out var was));
                var same = known ? Value(was!) == value : thing.Fixed != null && value == "";
                if (!same) Tell(thing.Id + value, thing.Name + Reopen);
            }

            foreach (var thing in before.Values) Tell(thing.Id, thing.Name + Reopen);
        }
        catch (Problem problem)
        {
            Tell(problem.Message, problem.Message);
        }

        _told = now;
    }

    /// <summary>Plays the scenes with this in their name or file. Says if all went well.</summary>
    public bool Scenes(string which) =>
        Check() && Result(which, Ask($"{Changed()} mw.scenes(ID, {Build.Quote(which)})"));

    private bool Result(string which, string answer)
    {
        if (answer.Split(' ') is not [var count, var failed, var checks, var seconds])
        {
            throw new Problem(answer);
        }

        Say(count == "0" ? $"no scene has \"{which}\" in its name or file"
            : $"scenes: {count}, checks: {checks}, failed: {failed}, in {seconds} s");
        return count != "0" && failed == "0";
    }

    /// <summary>
    /// Plays the map's first minute, or scenes, as two different players. Says whether both came
    /// to the same.
    /// </summary>
    public bool Twin(string scenes)
    {
        var well = Check();
        var twin = _twin = new Twin();
        foreach (var second in new[] { false, true })
        {
            if (!well) return false;
            var look = second ? new Look(true, "reforged", 1280, 720)
                : new Look(true, "classic", 800, 600);
            Say($"as player {(second ? 2 : 1)}, in {look.Graphics} graphics");
            using (_game = new Warcraft(f => _build.Write(f, Kind.Waiting), look, Say, null))
            {
                var answers = $"{{ {string.Join(", ", twin.Answers.Select(Build.Quote))} }}";
                var answer = Ask(
                    $"mw.twin(ID, {Build.Quote(scenes)}, 60, {(second ? answers : "nil")})",
                    () => twin.Differs != null);
                if (answer.StartsWith("ERROR ")) throw new Problem(answer);
                if (scenes != "" && twin.Differs == null) well = Result(scenes, answer);
            }

            twin.Second = true;
        }

        Say(twin.Differs ?? $"the same in all {twin.Looks} looks, two each second");
        return well && twin.Differs == null && twin.Looks > 0;
    }

    /// <summary>
    /// Runs code in the open map and tells what it returns, or ends it when nobody waits for that.
    /// </summary>
    public bool Do(string code, Func<bool> gone)
    {
        _sources.Look();
        var (lua, problems) = _sources.Try(code);
        problems.ForEach(Say);
        if (problems.Count > 0) return false;
        var answer = Ask($"mw.run(ID, {Build.Quote(lua)})", gone);
        if (answer == "") Ask("mw.quit(ID)");
        var well = answer.StartsWith("OK ");
        if (answer != "stopped") Say(well ? answer[3..] : answer);
        return well;
    }

    /// <summary>Saves a picture of the open game.</summary>
    public bool Picture(string file)
    {
        Say(Game.Picture(file));
        return true;
    }

    public void Dispose()
    {
        _game?.Dispose();
        _sources.Dispose();
    }
}
