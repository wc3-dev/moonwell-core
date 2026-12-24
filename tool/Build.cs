using System.Text;
using System.Text.RegularExpressions;
using Mw.Code;
using War3Net.IO.Mpq;

namespace Mw;

/// <summary>
/// What a map is written for: one to play, one of its own that plays at once and is joined to the
/// tool, or one that waits for what the tool asks.
/// </summary>
public enum Kind { Finished, Played, Waiting }

/// <summary>
/// Puts a map together: the World Editor's files as they are, the code as Lua behind the World
/// Editor's script, the object data that the code defines, and the map's own files.
/// </summary>
public sealed class Build(Project project, Sources sources, Names names)
{
    /// <summary>The unit types and the like of the map that was last written.</summary>
    public List<Thing> Things { get; private set; } = [];

    /// <summary>
    /// Finds the object data that the code defines now. What the World Editor's script makes is
    /// there too, as things that are nothing.
    /// </summary>
    public List<Thing> Find(bool finished = false)
    {
        var theirs = Regex.Matches(project.Script, @"(?m)^(gg_\w+)\s*=").Select(m => m.Groups[1])
            .Select(n => $"{n} = nothing\n");
        return Objects.Find($"{string.Concat(theirs)}local {Table(finished, true)}"
            + Load("loops", "boot", "objects"), names);
    }

    /// <summary>Throws what would keep the map from being written.</summary>
    public void Try() => Objects.Write(project.Map, Find(), names);

    /// <summary>Writes the finished map, or one that is joined to the tool.</summary>
    public void Write(string file, Kind kind)
    {
        var finished = kind == Kind.Finished;
        Things = Find(finished);
        var files = Objects.Write(project.Map, Things, names);
        foreach (var (name, path) in Project.Files(project.Map))
        {
            files.TryAdd(name, Project.Bytes(path));
        }

        foreach (var (name, path) in Project.Files(Path.Combine(project.Folder, "files")))
        {
            files[name] = Project.Bytes(path);
        }

        var own = Table(finished, !finished);
        if (kind == Kind.Played) own += "mw.first = true\n";
        if (!finished) own += Load("link", "scenes", "twin");
        own += Load("loops", "boot");
        files["war3map.lua"] = Encoding.UTF8.GetBytes(
            $"{project.Script}\ndo -- from here on it is mw's\nlocal {own}end\n");

        var builder = new MpqArchiveBuilder();
        foreach (var (name, bytes) in files.OrderBy(f => f.Key, StringComparer.Ordinal))
        {
            builder.AddFile(MpqFile.New(new MemoryStream(bytes), name.Replace('/', '\\')));
        }

        Directory.CreateDirectory(Path.GetDirectoryName(file)!);
        builder.SaveTo(file, new MpqArchiveCreateOptions
        {
            ListFileCreateMode = MpqFileCreateMode.Overwrite,
            AttributesCreateMode = MpqFileCreateMode.Prune,
            BlockSize = 3,
        });
    }

    private static string Load(params string[] files) => string.Concat(
        files.Select(f => $"load(mw.files['tool/{f}.luau'], '=tool/{f}.luau')(mw)\n"));

    // The table that the files in lua/ share: what the tool knows of the game, and all code or that
    // of a finished map.
    private string Table(bool finished, bool all)
    {
        var text = new StringBuilder("mw = { files = {}, natives = {} }\n");
        text.Append($"mw.finished = {(finished ? "true" : "false")}\n");
        foreach (var kind in new[] { "changes", "own", "private" })
        {
            text.Append($"mw.natives.{kind} = '{names.Lists[kind]}'\n");
        }

        foreach (var (file, lua) in sources.Lua)
        {
            var stays = file.StartsWith("core/") || file.StartsWith("code/")
                || file.StartsWith('@') || file is "tool/loops.luau" or "tool/boot.luau";
            if (stays || all) text.Append($"mw.files['{Name(file)}'] = {Quote(lua)}\n");
        }

        return text.ToString();
    }

    /// <summary>A file's name between Lua's single quotes.</summary>
    public static string Name(string file) => file.Replace("'", "\\'");

    /// <summary>A text as Lua writes it, with its lines as they are.</summary>
    public static string Quote(string text)
    {
        var bar = "";
        while (text.Contains($"]{bar}]") || text.EndsWith($"]{bar}")) bar += "=";
        return $"[{bar}[\n{text}]{bar}]";
    }
}
