using System.Diagnostics;

namespace Mw;

/// <summary>Sees when files of a map are saved.</summary>
public sealed class Saves : IDisposable
{
    private readonly List<FileSystemWatcher> _watchers = [];
    private readonly List<(string Folder, string? Other)> _later = []; // folders not there yet
    private readonly HashSet<string> _other = [];
    private readonly Lock _lock = new();
    private Stopwatch? _first, _last;

    public Saves(Project project)
    {
        Watch(Path.Combine(project.Folder, "code"), null);
        Watch(Path.Combine(project.Folder, "scenes"), null);
        if (project.OwnCore) Watch(project.Core, null);
        Watch(project.Modules, null);
        Watch(Path.Combine(project.Folder, "files"), "files/");
        Watch(project.Map, Path.GetFileName(project.Map) + "/");
    }

    private void Saw(string? other)
    {
        lock (_lock)
        {
            if (other != null) _other.Add(other);
            _first ??= Stopwatch.StartNew();
            _last = Stopwatch.StartNew();
        }
    }

    private void Watch(string folder, string? other)
    {
        if (!Directory.Exists(folder))
        {
            _later.Add((folder, other));
            return;
        }

        var watcher = new FileSystemWatcher(folder) { IncludeSubdirectories = true };
        void Seen(object sender, FileSystemEventArgs e) =>
            Saw(other == null ? null : other + e.Name?.Replace('\\', '/'));
        watcher.Changed += Seen;
        watcher.Created += Seen;
        watcher.Deleted += Seen;
        watcher.Renamed += Seen;
        watcher.Error += (_, _) => // too much at once, or the folder is gone: it is watched anew
        {
            lock (_lock) _later.Add((folder, other));
            watcher.Dispose();
        };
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
            foreach (var late in _later.FindAll(l => Directory.Exists(l.Folder)))
            {
                _later.Remove(late);
                Watch(late.Folder, late.Other);
                Saw(late.Other);
            }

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
