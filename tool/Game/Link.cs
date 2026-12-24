using System.Diagnostics;
using System.Text;
using System.Text.RegularExpressions;

namespace Mw.Game;

/// <summary>
/// Talks with the open map through numbered files: the map looks for the next one of the tool's, in
/// which the only thing the game lets a file do is to set a text, and writes files of its own.
/// </summary>
public sealed partial class Link
{
    private readonly string _folder = Path.Combine(Paths.Documents, "CustomMapData", "mw");
    private readonly List<string> _kept = [];
    private int _asked, _heard = 1;
    private (int From, int To) _lost;

    public Link()
    {
        Directory.CreateDirectory(_folder);
        Clean();
    }

    /// <summary>Removes the files of a game that has closed.</summary>
    public void Clean()
    {
        var ours = Directory.GetFiles(_folder).Where(f => Ours().IsMatch(Path.GetFileName(f)));
        foreach (var file in ours) File.Delete(file);
    }

    [GeneratedRegex(@"^((in|out)-\d+|loaded)\.(txt|new)$")]
    private static partial Regex Ours();

    /// <summary>When the map last said anything.</summary>
    public Stopwatch Silent { get; } = Stopwatch.StartNew();

    /// <summary>
    /// Whether a saved game was loaded, in which all is as it was then. Whoever sees to it says no.
    /// </summary>
    public bool Loaded { get; set; }

    /// <summary>Whether the loaded game was saved before a question, and won't answer it.</summary>
    public bool Lost(int id) => id >= _lost.From && id < _lost.To;

    /// <summary>Plays Lua in the map: <c>$ID</c> in it is this question's number.</summary>
    public int Ask(string lua)
    {
        var id = ++_asked;
        var text = $"{id}|local mw = ... {lua.Replace("$ID", id.ToString())}";
        text = text.Replace("\\", "\\\\").Replace("\"", "\\\"");
        text = text.Replace("\r", "").Replace("\n", "\\n");
        var file = Path.Combine(_folder, $"in-{id}");
        File.WriteAllText(file + ".new", $"""
            function PreloadFiles takes nothing returns nothing

            	call PreloadStart()
            	call BlzSetAbilityTooltip('AHbz', "{text}", 0)
            	call PreloadEnd( 0.0 )

            endfunction

            """);
        File.Move(file + ".new", file + ".txt", true);
        return id;
    }

    /// <summary>
    /// Whether the map has said that it is open. What it says with that is kept for the next look.
    /// </summary>
    public bool Opened()
    {
        _kept.AddRange(Hear());
        return _kept.Remove("open");
    }

    /// <summary>The lines that the map has said since the last look.</summary>
    public List<string> Hear()
    {
        var lines = _kept.ToList();
        _kept.Clear();
        if (Read("loaded")?.Split(' ') is [var next, var was])
        {
            _lost = (int.Parse(was), int.Parse(next));
            (_asked, _heard, Loaded) = (_lost.To - 1, _lost.To, true);
        }

        for (; ; _heard++)
        {
            if (Read($"out-{_heard}") is not { } text) return lines;
            lines.AddRange(text.Split('\n'));
            Silent.Restart();
        }
    }

    // What the map has written, once. It lies in pieces between `call Preload( "")` and `//" )`.
    private string? Read(string name)
    {
        var path = Path.Combine(_folder, name + ".txt");
        if (!File.Exists(path)) return null;
        string file;
        try
        {
            file = File.ReadAllText(path, Encoding.Latin1).Replace("\r", "");
            if (!file.Contains("endfunction")) return null; // still being written
            File.Delete(path);
        }
        catch (IOException)
        {
            return null;
        }

        var text = new StringBuilder();
        var ours = false;
        foreach (var line in file.Split('\n'))
        {
            if (line.TrimStart() == "call Preload( \"\")") ours = true;
            else if (line.StartsWith("//\" )")) ours = false;
            else if (ours) text.Append(line);
        }

        text.Replace("\\\\", "\\");
        var whole = Regex.Replace(text.ToString(), "~(.)", m => m.Value == "~n" ? "\n" : "~");
        return Encoding.UTF8.GetString(Encoding.Latin1.GetBytes(whole));
    }
}
