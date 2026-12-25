using System.Text.Json;

namespace Mw;

/// <summary>Something that whoever called the tool can put right.</summary>
public class Problem(string message) : Exception(message);

/// <summary>A map's folder, and what its <c>mw.json</c> says.</summary>
public sealed class Project
{
    public static readonly string Version = typeof(Project).Assembly.GetName().Version!.ToString(3);

    public Project(string folder)
    {
        Folder = Path.GetFullPath(folder);
        Read();
    }

    /// <summary>Reads mw.json, which can change while the map is open.</summary>
    public void Read()
    {
        var file = Path.Combine(Folder, "mw.json");
        if (!File.Exists(file))
        {
            throw new Problem(
                $"{Folder} is not a map's folder: it has no mw.json. `mw new <name>` makes one");
        }

        var (name, core, map, modules) = (Path.GetFileName(Folder), "", "map.w3x", "modules");
        try
        {
            using var json = JsonDocument.Parse(Text(file) ?? "");
            foreach (var entry in json.RootElement.EnumerateObject())
            {
                var value = entry.Value.GetString()
                    ?? throw new JsonException($"\"{entry.Name}\" is null");
                if (entry.Name == "name") name = value;
                else if (entry.Name == "core") core = value;
                else if (entry.Name == "map") map = value;
                else if (entry.Name == "modules") modules = value;
                else throw new Problem($"mw.json: there is no \"{entry.Name}\": "
                    + "name, core, map or modules");
            }
        }
        catch (Exception e) when (e is JsonException or InvalidOperationException)
        {
            throw new Problem($"mw.json: {e.Message}");
        }

        var own = core.StartsWith('.');
        var coreAt = Path.GetFullPath(own ? core : "core", own ? Folder : AppContext.BaseDirectory);
        var mapAt = Path.GetFullPath(map, Folder);
        if (!own && core != Version)
        {
            throw new Problem($"this map is made for core {core}, and this is {Version}. "
                + $"Read what changed, then set \"core\" to \"{Version}\" in mw.json");
        }

        if (!File.Exists(Path.Combine(coreAt, "start.luau")))
        {
            throw new Problem($"mw.json: there is no core in {coreAt}");
        }

        if (!File.Exists(Path.Combine(mapAt, "war3map.lua")))
        {
            throw new Problem(
                File.Exists(mapAt) ? $"{map} is a file: save it as a folder in the World Editor"
                : !Directory.Exists(mapAt) ? $"there is no {map}, which the World Editor saves"
                : $"{map} has no war3map.lua: set its script language to Lua in the World Editor");
        }

        (Name, OwnCore, Core, Map) = (name, own, coreAt, mapAt);
        Modules = Path.GetFullPath(modules, Folder);
    }

    public string Folder { get; }
    public string Name { get; private set; } = "";

    /// <summary>The World Editor's map, a folder.</summary>
    public string Map { get; private set; } = "";

    /// <summary>The core's files: those beside the tool, or where the core is worked on.</summary>
    public string Core { get; private set; } = "";

    public bool OwnCore { get; private set; }

    /// <summary>The folder with a folder for each module that <c>require</c> can name.</summary>
    public string Modules { get; private set; } = "";

    /// <summary>What the World Editor wrote as the map's script.</summary>
    public string Script => Text(Path.Combine(Map, "war3map.lua"))
        ?? throw new Problem("war3map.lua can't be read");

    /// <summary>Reads a file, and lets an editor save it meanwhile.</summary>
    public static byte[] Bytes(string path)
    {
        const FileShare All = FileShare.ReadWrite | FileShare.Delete;
        using var file = new FileStream(path, FileMode.Open, FileAccess.Read, All);
        var bytes = new byte[file.Length];
        file.ReadExactly(bytes);
        return bytes;
    }

    /// <summary>
    /// Reads a text in the same way. While an editor saves a file, it is locked or empty for a
    /// moment. Gives null for one that is gone.
    /// </summary>
    public static string? Text(string path)
    {
        for (var tries = 0; tries < 100; tries++, Thread.Sleep(10))
        {
            try
            {
                var text = new StreamReader(new MemoryStream(Bytes(path))).ReadToEnd();
                var done = text != "" || tries == 10 || !New(File.GetLastWriteTimeUtc(path));
                if (done) return text.Replace("\r", "");
            }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException)
            {
                // it is tried again
            }
        }

        return null;
    }

    /// <summary>Whether that is so short ago that a file can change and keep its time.</summary>
    public static bool New(DateTime written) =>
        DateTime.UtcNow - written < TimeSpan.FromSeconds(1);

    /// <summary>The names of the folders in a folder.</summary>
    public static string[] Folders(string folder) => !Directory.Exists(folder) ? []
        : [.. Directory.GetDirectories(folder).Select(f => Path.GetFileName(f))];

    /// <summary>The files below a folder, with the path that they have in a map.</summary>
    public static IEnumerable<(string Name, string Path)> Files(string folder, string kind = "*") =>
        !Directory.Exists(folder) ? []
        : Directory.EnumerateFiles(folder, kind, SearchOption.AllDirectories)
            .Where(f => !Path.GetFileName(f).StartsWith('.')) // an editor's, or the system's
            .Select(f => (Name: Path.GetRelativePath(folder, f).Replace('\\', '/'), Path: f))
            .OrderBy(f => f.Name, StringComparer.Ordinal);
}
