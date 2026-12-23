using System.Text.RegularExpressions;
using Mw.Code;
using Xunit;

namespace Mw.Tests;

/// <summary>What keeps this small. To raise one of these numbers is a decision, no fix.</summary>
public sealed partial class LimitTests
{
    [GeneratedRegex(@"^\s*(--|//)")]
    private static partial Regex Comment();

    private static int Lines(IEnumerable<(string Name, string Text)> files) => files
        .Sum(f => f.Text.Split('\n').Count(l => l.Trim() != "" && !Comment().IsMatch(l)));

    [Fact]
    public void TheCoreHasAtMost800LinesOfCode() =>
        Assert.InRange(Lines(Repository.Files("core", ".luau")), 1, 800);

    [Fact]
    public void TheToolHasAtMost5000LinesOfCode() =>
        Assert.InRange(Lines(Repository.Files("tool", ".cs", ".luau", ".mjs")), 1, 5000);

    [Fact]
    public void TheManualHasAtMost300Lines() =>
        Assert.InRange(Manual.TrimEnd().Split('\n').Length, 1, 300);

    [Fact]
    public void NoLineHasMoreThan100Letters()
    {
        var files = new[] { "core", "tool", "tests", "new", "testmap", "testsave" }
            .SelectMany(f => Repository.Files(f, ".luau", ".cs", ".mjs"))
            .Append(("manual.md", Manual)).Append(("README.md", Text("README.md")));
        var wrong = files.SelectMany(f => f.Item2.Split('\n').Index()
            .Where(l => l.Item.Length > 100 && !l.Item.Contains("[InlineData("))
            .Select(l => $"{f.Item1}:{l.Index + 1}"));
        Assert.Empty(wrong);
    }

    [Fact]
    public void TheCoreHasAtMost60NamesAndAllAreInTheManual()
    {
        var names = Repository.Files("core", ".luau").Where(f => f.Name != "core/start.luau")
            .SelectMany(f => Luau.Read(f.Name, f.Text).Declares)
            .Select(d => Regex.Match(d, @"^declare (function )?(\w+)").Groups[2].Value)
            .Where(n => n != "").ToList();
        Assert.InRange(names.Count, 1, 60);
        Assert.DoesNotContain(names, n => !Regex.IsMatch(Manual, $@"`{n}\b|\b{n}\("));
    }

    private static string Manual => Text("manual.md");

    private static string Text(string file) =>
        File.ReadAllText(Path.Combine(Repository.Folder, file)).Replace("\r", "");
}
