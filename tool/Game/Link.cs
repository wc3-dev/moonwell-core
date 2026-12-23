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
    private int _asked, _heard = 1;

    public Link()
    {
        Directory.CreateDirectory(_folder);
        foreach (var file in Directory.GetFiles(_folder, "*.txt").Where(f => Ours().IsMatch(Path.GetFileName(f)))) File.Delete(file);
    }

    [GeneratedRegex(@"^(in|out)-\d+\.(txt|new)$")]
    private static partial Regex Ours();

    /// <summary>When the map last said anything.</summary>
    public Stopwatch Silent { get; } = Stopwatch.StartNew();

    /// <summary>Plays Lua in the map's side of the link, with the number of this question put in for ID.</summary>
    public int Ask(string lua)
    {
        var id = ++_asked;
        var text = $"{id}|local mw = ... {lua.Replace("$ID", id.ToString())}";
        text = text.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\r", "").Replace("\n", "\\n");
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

    /// <summary>The lines that the map has said since the last look.</summary>
    public List<string> Hear()
    {
        var lines = new List<string>();
        for (; ; _heard++)
        {
            var file = Path.Combine(_folder, $"out-{_heard}.txt");
            string text;
            try
            {
                text = File.ReadAllText(file, Encoding.Latin1).Replace("\r", "");
                if (!text.Contains("endfunction")) return lines; // still being written
                File.Delete(file);
            }
            catch (IOException)
            {
                return lines;
            }

            lines.AddRange(Said(text).Split('\n'));
            Silent.Restart();
        }
    }

    // The map's text lies in pieces between `call Preload( "")` and `//" )`.
    private static string Said(string file)
    {
        var text = new StringBuilder();
        var ours = false;
        foreach (var line in file.Split('\n'))
        {
            if (line.TrimStart() == "call Preload( \"\")") ours = true;
            else if (line.StartsWith("//\" )")) ours = false;
            else if (ours) text.Append(line);
        }

        var whole = Regex.Replace(text.Replace("\\\\", "\\").ToString(), "~(.)", m => m.Groups[1].Value == "n" ? "\n" : "~");
        return Encoding.UTF8.GetString(Encoding.Latin1.GetBytes(whole));
    }
}
