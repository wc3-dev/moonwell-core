using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;

namespace Mw.Game;

/// <summary>
/// Keeps the player's own settings as they are: the game writes the ones it was started with into
/// its file, so the file can't be written while such a game runs. Only one game runs at a time, and
/// Moonwell's runner takes turns by the same lock.
/// </summary>
public sealed class Settings : IDisposable
{
    private static readonly string Mine =
        Path.Combine(Paths.Of(Environment.SpecialFolder.LocalApplicationData), "Moonwell");

    private const string Ours = "mw: ";
    private readonly FileStream _lock;
    private readonly FileInfo _file = new(Path.Combine(Paths.Documents, "War3Preferences.txt"));
    private readonly string _mark = Path.Combine(Mine, "mw.settings"); // while it can't be written
    private readonly List<PosixSignalRegistration> _closed;

    public Settings(Action<string> say)
    {
        Directory.CreateDirectory(Mine);
        var path = Path.Combine(Mine, "War3Preferences.lock");
        var waited = Stopwatch.StartNew();
        for (var told = false; ; Thread.Sleep(200))
        {
            var who = "a Warcraft III that mw did not open";
            FileStream? held = null;
            try
            {
                held = File.Open(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.Read);
                if (Process.GetProcessesByName("Warcraft III").Length == 0)
                {
                    _lock = held;
                    break;
                }
            }
            catch (IOException)
            {
                who = Holder(path);
            }

            held?.Dispose();
            if (waited.Elapsed.TotalMinutes > 30) throw new Problem($"{who} is still open");
            if (!told) say($"waiting for {who} to close");
            told = true;
        }

        _lock.SetLength(0);
        var (process, now) = (Environment.ProcessId, DateTime.UtcNow);
        var mine = $"{Ours}{Environment.CurrentDirectory}";
        _lock.Write(Encoding.UTF8.GetBytes($"{mine}\nprocess {process}\nsince {now:O}\n"));
        _lock.Flush();
        // when the terminal's window or the computer is closed there is no time for more than this
        _closed = [.. new[] { PosixSignal.SIGHUP, PosixSignal.SIGTERM }
            .Select(s => PosixSignalRegistration.Create(s, _ => Free()))];
        Free(); // in case that the tool was ended the hard way
        if (!_file.Exists || _file.IsReadOnly) return;
        File.WriteAllText(_mark, _file.FullName);
        _file.IsReadOnly = true;
    }

    // Who holds the lock, by its first line.
    private static string Holder(string path)
    {
        const string Other = "another tool's Warcraft III";
        try
        {
            var line = Project.Text(path).Split('\n')[0];
            return line.StartsWith(Ours) ? $"the game on {line[Ours.Length..]}" : Other;
        }
        catch (IOException)
        {
            return Other;
        }
    }

    private void Free()
    {
        if (!File.Exists(_mark)) return;
        _file.Refresh();
        if (_file.Exists) _file.IsReadOnly = false;
        File.Delete(_mark);
    }

    public void Dispose()
    {
        Free();
        _closed.ForEach(c => c.Dispose());
        _lock.Dispose();
    }
}

/// <summary>Where the game is on this computer.</summary>
public static class Paths
{
    public static readonly string Documents =
        Path.Combine(Of(Environment.SpecialFolder.MyDocuments), "Warcraft III");

    public static string Of(Environment.SpecialFolder folder) => Environment.GetFolderPath(folder);

    /// <summary>The game's folder: what the variable WARCRAFT3 says, or the usual one.</summary>
    public static string Game
    {
        get
        {
            var folder = Environment.GetEnvironmentVariable("WARCRAFT3")
                ?? Path.Combine(Of(Environment.SpecialFolder.ProgramFilesX86), "Warcraft III");
            return File.Exists(Path.Combine(folder, ".build.info")) ? folder : throw new Problem(
                $"there is no Warcraft III in {folder}: set the variable WARCRAFT3 to its folder");
        }
    }
}
