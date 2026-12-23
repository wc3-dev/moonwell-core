using System.Diagnostics;

namespace Mw.Game;

/// <summary>
/// Keeps the player's own settings as they are: the game writes the ones it was started with into
/// its file, so the file can't be written while such a game runs. Only one game runs at a time, and
/// Moonwell's runner takes turns by the same lock.
/// </summary>
public sealed class Settings : IDisposable
{
    private static readonly string Mine =
        Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Moonwell");

    private readonly FileStream _lock;
    private readonly FileInfo _file = new(Path.Combine(Paths.Documents, "War3Preferences.txt"));
    private readonly string _mark = Path.Combine(Mine, "mw.settings"); // there while the file can't be written

    public Settings(Action<string> say)
    {
        Directory.CreateDirectory(Mine);
        var path = Path.Combine(Mine, "War3Preferences.lock");
        var waited = Stopwatch.StartNew();
        for (var told = false; ; Thread.Sleep(1000))
        {
            var who = "a Warcraft III that mw did not open";
            FileStream? held = null;
            try
            {
                held = new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.Read);
                if (Process.GetProcessesByName("Warcraft III").Length == 0)
                {
                    _lock = held;
                    break;
                }
            }
            catch (IOException)
            {
                who = "another tool's Warcraft III";
            }

            held?.Dispose();
            if (waited.Elapsed.TotalMinutes > 30) throw new Problem($"{who} is still open: close it first");
            if (!told) say($"waiting for {who} to close");
            told = true;
        }

        _lock.SetLength(0);
        _lock.Write(System.Text.Encoding.UTF8.GetBytes($"mw\nprocess {Environment.ProcessId}\nsince {DateTime.UtcNow:O}\n"));
        _lock.Flush();
        if (File.Exists(_mark)) Free(); // the tool was ended the hard way
        if (!_file.Exists || _file.IsReadOnly) return;
        File.WriteAllText(_mark, _file.FullName);
        _file.IsReadOnly = true;
    }

    private void Free()
    {
        _file.Refresh();
        if (_file.Exists) _file.IsReadOnly = false;
        File.Delete(_mark);
    }

    public void Dispose()
    {
        if (File.Exists(_mark)) Free();
        _lock.Dispose();
    }
}

/// <summary>Where the game is on this computer.</summary>
public static class Paths
{
    public static readonly string Documents =
        Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments), "Warcraft III");

    /// <summary>The game's folder: as the variable WARCRAFT3 says, or where it is usually.</summary>
    public static string Game
    {
        get
        {
            var folder = Environment.GetEnvironmentVariable("WARCRAFT3")
                ?? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), "Warcraft III");
            return File.Exists(Path.Combine(folder, ".build.info")) ? folder
                : throw new Problem($"there is no Warcraft III in {folder}: set the variable WARCRAFT3 to its folder");
        }
    }
}
