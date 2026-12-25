using System.Diagnostics;

namespace Mw;

/// <summary>Sees when files of a map are saved, in the folders that its mw.json names.</summary>
public sealed class Saves : IDisposable
{
    private readonly Project _project;
    private readonly Dictionary<string, FileSystemWatcher> _watchers = []; // by what they watch
    private readonly HashSet<string> _other = [];
    private readonly Lock _lock = new();
    private Stopwatch? _first, _last;

    public Saves(Project project)
    {
        _project = project;
        Watch(false);
    }

    // Watches the folders that are there. What is in one that has come since is `news`.
    private void Watch(bool news)
    {
        foreach (var (watched, other) in new[]
        {
            ("mw.json", null), ("code/*", null), ("scenes/*", null), ("files/*", "files/"),
            (_project.Core + "/*", null), (_project.Modules + "/*", null),
            (_project.Map + "/*", Path.GetFileName(_project.Map) + "/"),
        })
        {
            var all = Path.Combine(_project.Folder, watched);
            var (folder, kind) = (Path.GetDirectoryName(all)!, Path.GetFileName(all));
            if (_watchers.ContainsKey(all) || !Directory.Exists(folder)) continue;
            var watcher = _watchers[all] = new FileSystemWatcher(folder, kind);
            watcher.IncludeSubdirectories = kind == "*";
            void Seen(object? sender, FileSystemEventArgs? e)
            {
                lock (_lock)
                {
                    if (other != null) _other.Add(other + e?.Name?.Replace('\\', '/'));
                    _first ??= Stopwatch.StartNew();
                    _last = Stopwatch.StartNew();
                }
            }

            watcher.Changed += Seen;
            watcher.Created += Seen;
            watcher.Deleted += Seen;
            watcher.Renamed += Seen;
            watcher.Error += (_, _) => // too much at once, or it is gone: it is watched anew
            {
                lock (_lock) _watchers.Remove(all);
                watcher.Dispose();
            };
            watcher.EnableRaisingEvents = true;
            if (news) Seen(null, null);
        }
    }

    /// <summary>
    /// Whether something was saved, and the saving is over: an editor may write a file in steps.
    /// Gives how long ago it began, and the files that are not code.
    /// </summary>
    public bool Next(out Stopwatch since, out string[] other)
    {
        lock (_lock)
        {
            Watch(true);
            (since, other) = (_first!, []);
            if (_last == null || _last.ElapsedMilliseconds < 10) return false;
            other = [.. _other];
            _other.Clear();
            _first = _last = null;
            return true;
        }
    }

    public void Dispose()
    {
        lock (_lock) foreach (var watcher in _watchers.Values) watcher.Dispose();
    }
}
