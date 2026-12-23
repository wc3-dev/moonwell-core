using System.Text.Json;

namespace Mw;

/// <summary>Something that whoever called the tool can put right. It is told without more ado.</summary>
public class Problem(string message) : Exception(message);

/// <summary>A map's folder, and what its <c>mw.json</c> says.</summary>
public sealed class Project
{
    public static readonly string Version = typeof(Project).Assembly.GetName().Version!.ToString(3);

    public Project(string folder)
    {
        Folder = Path.GetFullPath(folder);
        var file = Path.Combine(Folder, "mw.json");
        if (!File.Exists(file))
        {
            throw new Problem($"{Folder} is not a map's folder: it has no mw.json. `mw new <name>` makes one.");
        }

        var (name, core, map) = (Path.GetFileName(Folder), "", "map.w3x");
        try
        {
            using var json = JsonDocument.Parse(File.ReadAllText(file));
            foreach (var entry in json.RootElement.EnumerateObject())
            {
                var value = entry.Value.GetString()!;
                if (entry.Name == "name") name = value;
                else if (entry.Name == "core") core = value;
                else if (entry.Name == "map") map = value;
                else throw new Problem($"mw.json: there is no \"{entry.Name}\", only name, core and map");
            }
        }
        catch (Exception e) when (e is JsonException or InvalidOperationException)
        {
            throw new Problem($"mw.json: {e.Message}");
        }

        (Name, OwnCore) = (name, core.StartsWith('.'));
        Core = Path.GetFullPath(OwnCore ? Path.Combine(Folder, core) : Path.Combine(AppContext.BaseDirectory, "core"));
        Map = Path.GetFullPath(Path.Combine(Folder, map));
        if (!OwnCore && core != Version)
        {
            throw new Problem($"this map is made for core {core}, and this is {Version}. Read what changed, then set "
                + $"\"core\" to \"{Version}\" in mw.json.");
        }

        if (!File.Exists(Path.Combine(Map, "war3map.lua")))
        {
            throw new Problem(File.Exists(Map) ? $"{map} is a file: save it as a folder in the World Editor"
                : Directory.Exists(Map) ? $"{map} has no war3map.lua: set its script language to Lua in the World Editor"
                : $"there is no {map}, the map as the World Editor saves it");
        }
    }

    public string Folder { get; }
    public string Name { get; }

    /// <summary>The World Editor's map, a folder.</summary>
    public string Map { get; }

    /// <summary>The core's files: those beside the tool, or a folder where the core itself is worked on.</summary>
    public string Core { get; }

    public bool OwnCore { get; }

    /// <summary>What the World Editor wrote as the map's script.</summary>
    public string Script => File.ReadAllText(Path.Combine(Map, "war3map.lua")).Replace("\r", "");

    /// <summary>The files below a folder, with the path that they have in a map.</summary>
    public static IEnumerable<(string Name, string Path)> Files(string folder, string pattern = "*") =>
        !Directory.Exists(folder) ? [] : Directory.EnumerateFiles(folder, pattern, SearchOption.AllDirectories)
            .Select(f => (Path.GetRelativePath(folder, f).Replace('\\', '/'), f)).OrderBy(f => f.Item1, StringComparer.Ordinal);
}
