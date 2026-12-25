using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text.RegularExpressions;

namespace Mw.Game;

/// <summary>How a game is opened: hidden or not, in which graphics, and in which size.</summary>
public sealed record Look(bool Hidden = false, string? Graphics = null, int Wide = 0, int High = 0)
{
    /// <summary>The game's three kinds of graphics, by the numbers it knows them by.</summary>
    public static readonly string[] Kinds = ["classic", "reforged", "definitive"];
}

/// <summary>A Warcraft III with a map open in it.</summary>
public sealed class Warcraft : IDisposable
{
    // the game keeps saves in a folder with the map's name
    private static readonly string Map = Path.Combine(
        Path.GetTempPath(), "moonwell-core", "mw.w3x");

    private readonly Settings _settings;
    private readonly PosixSignalRegistration[] _signals;
    private readonly Job _job;
    private readonly Stopwatch _open = Stopwatch.StartNew();
    private readonly Timer _looks; // for a crash, which takes 4 ms
    private bool _crashed, _over;

    /// <summary>
    /// Has a map written, when no other game is open, opens it and waits until it says that it
    /// plays. <paramref name="waits"/> is called again and again while another game is open.
    /// </summary>
    public Warcraft(Action<string> write, Look look, Action<string> say, Action<string>? waits)
    {
        var program = Path.Combine(Paths.Game, "_retail_", "x86_64", "Warcraft III.exe");
        _settings = new Settings(say, waits);
        var others = Crashes();
        _looks = new Timer(_ => _crashed |= Crashes().Except(others).Any(), null, 500, 500);
        // Ctrl+C ends the tool in the midst of whatever it does
        _signals = [.. new[] { PosixSignal.SIGINT, PosixSignal.SIGQUIT }
            .Select(s => PosixSignalRegistration.Create(s, _ => Dispose()))];
        try
        {
            Forget();
            write(Map);
            Link = new Link(Path.Combine(Paths.Documents, "CustomMapData", "mw"));
            Link.Clean();
            _open.Restart();
            var options = "-launch -nowfpause -windowmode windowedfullscreen";
            var kind = Array.IndexOf(Look.Kinds, look.Graphics);
            if (kind >= 0) options += $" -hd {kind}";
            _job = new Job(program, $"{options} -loadfile \"{Map}\"", look.Hidden);
            for (var next = 0.0; !Link.Opened(); Thread.Sleep(20))
            {
                if (_job.Ended) throw new Problem("the game closed as it started");
                if (Seconds > 150)
                {
                    throw new Problem(Holds(Map)
                        ? "the map does not start: its script may be broken"
                        : "the game never opened the map: is Battle.net open and signed in?");
                }

                if (Seconds < next) continue;
                next = Seconds + 2;
                if (look.Wide > 0) _job.Resize(look.Wide, look.High);
                if (Holds(Map)) _job.Press(0x20, 0x39); // the space bar, on from the loading screen
            }
        }
        catch
        {
            Dispose();
            throw;
        }
    }

    public Link Link { get; }

    /// <summary>How long ago the game was started.</summary>
    public double Seconds => _open.Elapsed.TotalSeconds;

    /// <summary>Whether the game is gone, by itself or in a crash.</summary>
    public bool Ended => _crashed || _job.Ended;

    // The windows that tell of a crash. They stay open, also those of other games.
    private static int[] Crashes() =>
        [.. Process.GetProcessesByName("BlizzardError").Select(p => p.Id)];

    // Removes what the tool's games have saved. A save is good for the very map that it was made
    // in, and where one is left the game writes the next under another name.
    private static void Forget()
    {
        var accounts = Path.Combine(Paths.Documents, "BattleNet");
        if (!Directory.Exists(accounts)) return;
        var few = new EnumerationOptions { RecurseSubdirectories = true, MaxRecursionDepth = 3 };
        foreach (var saves in Directory.GetDirectories(accounts, "CustomSaves", few))
        {
            var ours = Path.Combine(saves, Path.GetFileNameWithoutExtension(Map));
            if (!Directory.Exists(ours)) continue;
            foreach (var save in Directory.GetFiles(ours, "*.w3z")) File.Delete(save);
        }
    }

    // The game keeps a map open from the moment it reads it.
    private static bool Holds(string map)
    {
        try
        {
            using var file = new FileStream(map, FileMode.Open, FileAccess.Read, FileShare.None);
            return false;
        }
        catch (IOException)
        {
            return true;
        }
    }

    /// <summary>Goes on after the game has paused itself: F10 and Escape do that.</summary>
    public void Resume()
    {
        _job.Press(0x79, 0x44);
        Thread.Sleep(1000);
        _job.Press(0x1B, 0x01);
    }

    /// <summary>Has the game take a picture of itself. Gives the file's whole name.</summary>
    public string Picture(string file)
    {
        var folder = Path.Combine(Paths.Documents, "ScreenShots");
        Directory.CreateDirectory(folder);
        var before = Directory.GetFiles(folder).ToHashSet();
        _job.Press(0x2C, 0x137);
        var (size, waited) = (-1L, Stopwatch.StartNew());
        while (waited.Elapsed.TotalSeconds < 10)
        {
            Thread.Sleep(50);
            var made = Directory.GetFiles(folder).FirstOrDefault(f => !before.Contains(f));
            if (made == null) continue;
            var now = new FileInfo(made).Length;
            if (now > 0 && now == size)
            {
                var plain = Regex.Replace(file, @"\.(png|jpg|bmp|tga)$", "");
                var to = Path.GetFullPath(plain + Path.GetExtension(made));
                Directory.CreateDirectory(Path.GetDirectoryName(to)!);
                File.Move(made, to, true);
                return to;
            }

            size = now;
        }

        throw new Problem("the game took no picture");
    }

    public void Dispose()
    {
        lock (_open) // Ctrl+C does it on a thread of its own
        {
            if (_over) return;
            _over = true;
            _looks.Dispose();
            _job?.Dispose();
            try
            {
                Link?.Clean();
                Forget();
                File.Delete(Map);
            }
            catch (IOException)
            {
                // the next game to open does it
            }

            _settings.Dispose();
        }
    }
}
