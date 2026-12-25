using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;
using Mw.Code;

namespace Mw.Tests;

/// <summary>Where the files of the repository are.</summary>
public static class Repository
{
    public static readonly string Folder = Above();

    public static readonly Names Names = new(AppContext.BaseDirectory);

    private static string Above([CallerFilePath] string here = "") =>
        Path.GetDirectoryName(Path.GetDirectoryName(here))!;

    public static string Text(string file) =>
        File.ReadAllText(Path.Combine(Folder, file)).Replace("\r", "");

    /// <summary>The files of a kind below a folder, but not what is made or others wrote.</summary>
    public static IEnumerable<(string Name, string Text)> Files(
        string folder, params string[] kinds) =>
        Project.Files(Path.Combine(Folder, folder))
            .Where(f => kinds.Contains(Path.GetExtension(f.Name)))
            .Where(f => !$"/{f.Name}".Contains("/bin/") && !$"/{f.Name}".Contains("/obj/"))
            .Where(f => !f.Name.Contains("data/") && !f.Name.EndsWith("luau_analysis.js"))
            .Select(f => ($"{folder}/{f.Name}", File.ReadAllText(f.Path).Replace("\r", "")));

    /// <summary>A map in a folder of its own, with the core as it is here and the modules of the
    /// tests.</summary>
    public static Project Map(params (string File, string Text)[] files)
    {
        var folder = Directory.CreateTempSubdirectory("mw-test-").FullName;
        Directory.CreateDirectory(Path.Combine(folder, "code"));
        Directory.CreateDirectory(Path.Combine(folder, "scenes"));
        var here = Path.GetRelativePath(folder, Folder).Replace('\\', '/');
        var own = files.Any(f => f.File.StartsWith("map.w3x/")) ? "" : $"{here}/new/";
        if (own == "") Directory.CreateDirectory(Path.Combine(folder, "map.w3x"));
        File.WriteAllText(Path.Combine(folder, "mw.json"), $$"""
            {
              "name": "Test", "core": "{{here}}/core", "map": "{{own}}map.w3x",
              "modules": "{{here}}/tests/modules"
            }
            """);
        foreach (var (file, text) in files) File.WriteAllText(Path.Combine(folder, file), text);
        return new Project(folder);
    }

    /// <summary>Writes another value for a word of a map's mw.json.</summary>
    public static void Change(Project map, string word, string value)
    {
        var file = Path.Combine(map.Folder, "mw.json");
        var text = Regex.Replace(File.ReadAllText(file), $"\"{word}\": \"[^\"]*\"",
            $"\"{word}\": \"{value.Replace('\\', '/')}\"");
        File.WriteAllText(file, text);
    }
}
