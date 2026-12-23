using System.Diagnostics;

namespace Mw;

/// <summary>Sees when files of a map are saved.</summary>
public sealed class Saves : IDisposable
{
    private readonly List<FileSystemWatcher> _watchers = [];
    private readonly HashSet<string> _other = [];
    private readonly Lock _lock = new();
    private Stopwatch? _first, _last;

    public Saves(Project project)
    {
        Watch(Path.Combine(project.Folder, "code"), null);
        Watch(Path.Combine(project.Folder, "scenes"), null);
        if (project.OwnCore) Watch(project.Core, null);
        Watch(Path.Combine(project.Folder, "files"), "files/");
        Watch(project.Map, Path.GetFileName(project.Map) + "/");
    }

    private void Watch(string folder, string? other)
    {
        if (!Directory.Exists(folder)) return;
        var watcher = new FileSystemWatcher(folder) { IncludeSubdirectories = true };
        void Saw(object sender, FileSystemEventArgs e)
        {
            lock (_lock)
            {
                if (other != null) _other.Add(other + e.Name?.Replace('\\', '/'));
                _first ??= Stopwatch.StartNew();
                _last = Stopwatch.StartNew();
            }
        }

        watcher.Changed += Saw;
        watcher.Created += Saw;
        watcher.Deleted += Saw;
        watcher.Renamed += Saw;
        watcher.EnableRaisingEvents = true;
        _watchers.Add(watcher);
    }

    /// <summary>
    /// Whether something was saved, and the saving is over: an editor may write a file in steps.
    /// Gives how long ago it began, and the files that are not code.
    /// </summary>
    public bool Next(out Stopwatch since, out string[] other)
    {
        lock (_lock)
        {
            (since, other) = (_first!, []);
            if (_last == null || _last.ElapsedMilliseconds < 10) return false;
            other = [.. _other];
            _other.Clear();
            _first = _last = null;
            return true;
        }
    }

    public void Dispose() => _watchers.ForEach(w => w.Dispose());
}
