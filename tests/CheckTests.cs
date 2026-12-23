using System.Text.RegularExpressions;
using Mw.Code;
using Xunit;

namespace Mw.Tests;

/// <summary>What the tool says of the files of a map before it plays them.</summary>
public sealed partial class CheckTests : IClassFixture<CheckTests.Checked>
{
    /// <summary>One checker for all, since it takes a second to start.</summary>
    public sealed class Checked : IDisposable
    {
        public Project Project { get; } = Repository.Map(("code/main.luau", "print(1)"));
        public Sources Sources { get; }

        public Checked()
        {
            Sources = new Sources(Project, Repository.Names);
            Sources.Look();
            Assert.Empty(Sources.Problems());
        }

        public List<string> Problems(params (string File, string Text)[] files)
        {
            foreach (var (file, text) in files) File.WriteAllText(In(file), text);
            Sources.Look();
            var problems = Sources.Problems();
            foreach (var (file, _) in files)
            {
                if (file != "code/main.luau") File.Delete(In(file));
            }

            Sources.Look();
            return problems;
        }

        private string In(string file) => Path.Combine(Project.Folder, file);

        public void Dispose()
        {
            Sources.Dispose();
            Directory.Delete(Project.Folder, true);
        }
    }

    private readonly Checked _map;

    public CheckTests(Checked map) => _map = map;

    [Theory]
    [InlineData("testmap")]
    [InlineData("testsave")]
    public void TheCoreTheToolAndTheTestMapsHaveNoProblems(string map)
    {
        using var sources = new Sources(
            new Project(Path.Combine(Repository.Folder, map)), Repository.Names);
        sources.Look();
        Assert.Empty(sources.Problems());
    }

    [Fact]
    public void ANewMapHasNoProblems()
    {
        var files = Repository.Files("new", ".luau").Select(f => (f.Name["new/".Length..], f.Text));
        Assert.Empty(_map.Problems([.. files]));
        Assert.Empty(_map.Problems(("code/main.luau", "print(1)")));
    }

    // Pieces of code, one a line, and below a wrong one what is to be told of it.
    [Theory]
    [InlineData("right.txt")]
    [InlineData("wrong.txt")]
    public void MistakesAreToldAndRightCodeIsNotRefused(string list)
    {
        const string Before = "local u = spawn(\"hfoo\", Player(0), at(0, 0))\n";
        var pieces = new List<(string Code, string Told)>();
        foreach (var line in Repository.Text($"tests/{list}").TrimEnd().Split('\n'))
        {
            if (line.StartsWith("  ")) pieces[^1] = (pieces[^1].Code, line.Trim());
            else pieces.Add((line, ""));
        }

        var files = pieces.Select((p, i) => ($"code/p{i:000}.luau", Before + p.Code)).ToArray();
        var told = _map.Problems(files).ToLookup(p => p.Split(':')[0], p => p.Split(": ", 2)[1]);
        var seen = pieces.Select((_, i) => string.Join(" | ", told[$"code/p{i:000}.luau"]));
        var wrong = pieces.Zip(seen).Where(p => p.First.Told != p.Second)
            .Select(p => $"{p.First.Code}\n  {p.Second}");
        Assert.True(!wrong.Any(), "Told of these:\n" + string.Join('\n', wrong));
    }

    [Theory]
    [InlineData("local x = 1 +", "the end of the file was not expected")]
    [InlineData("if a, b then print(1) end", "'then' expected, not ','")]
    [InlineData("while true do wait(1)", "'end' expected, not the end of the file")]
    public void WhatCannotBeReadIsTold(string code, string told) =>
        Assert.Equal([$"code/a.luau:1: {told}"], _map.Problems(("code/a.luau", code)));

    // Each piece is checked with what the text has said before it: a boss, a hero, a spell.
    [Fact]
    public void TheCodeInTheManualAndTheReadmeHasNoProblems()
    {
        const string Spell = "return spell { id = 'A', name = '', target = 'point', cast = print }";
        const string Before = """
            local spot, player = at(0, 0), Player(0)
            local boss, hero = spawn("ogru", player, spot), spawn("Hpal", player, spot)
            local campfire, gg_rct_Camp = spot, Rect(0, 0, 9, 9)
            local storm = require "storm"
            """;
        var texts = Repository.Text("manual.md") + Repository.Text("README.md");
        var pieces = Piece().Matches(texts).Select(m => m.Groups[1].Value);
        Assert.InRange(pieces.Count(), 10, 30);
        foreach (var piece in pieces)
        {
            var folder = piece.StartsWith("scene(") ? "scenes" : "code";
            Assert.Empty(_map.Problems(
                ("code/storm.luau", Spell), ($"{folder}/a.luau", $"{Before}\n{piece}")));
        }
    }

    [GeneratedRegex("```lua\n(.*?)```", RegexOptions.Singleline)]
    private static partial Regex Piece();

    [Fact]
    public void WhatIsDrawnInTheWorldEditorHasItsNameThere()
    {
        const string Script = "gg_rct_Camp = nil\ngg_unit_hfoo_0001 = nil\nfunction main() end";
        var map = Repository.Map(("map.w3x/war3map.lua", Script), ("code/main.luau", """
            for _, u in near(gg_rct_Camp, 0) do print(distance(u, gg_unit_hfoo_0001)) end
            print(near(gg_rct_Campp, 0), GetUnitName(gg_rct_Camp))
            """));
        using var sources = new Sources(map, Repository.Names);
        sources.Look();
        var told = sources.Problems();
        Directory.Delete(map.Folder, true);
        Assert.Equal([
            "code/main.luau:2: there is no gg_rct_Campp: did you mean gg_rct_Camp?",
            "code/main.luau:2: Expected this to be 'unit?', but got 'rect'",
        ], told);
    }

    [Fact]
    public void ObjectDataBelongsInAFileOfItsOwn()
    {
        const string Code = "local a = unitType { id = 'h000', from = 'hfoo' } print(a)";
        Assert.Empty(_map.Problems(("code/a.luau", Code)));
        var told = _map.Problems(("code/main.luau", Code), ("scenes/a.luau", Code));
        Assert.Equal(2, told.Count);
        Assert.All(told, t => Assert.Contains("unitType belongs in another file of code/", t));
        _map.Problems(("code/main.luau", "print(1)"));
    }

    [Fact]
    public void AFileThatIsGoneIsForgotten()
    {
        const string Uses = "print(require 'a')";
        Assert.Empty(_map.Problems(("code/a.luau", "return 5"), ("code/b.luau", Uses)));
        var told = _map.Problems(("code/b.luau", Uses));
        Assert.Equal(["code/b.luau:1: there is no code/a.luau"], told);
    }

    [Fact]
    public void FilesThatUseAChangedOneAreCheckedAgain()
    {
        var map = Repository.Map(
            ("code/main.luau", "print(require 'b')"), ("code/a.luau", "return { x = 5 }"),
            ("code/b.luau", "local c = require 'c' return c.a.x + 1"),
            ("code/c.luau", "return { a = require('a') }"));
        using var sources = new Sources(map, Repository.Names);
        List<string> After(string? text)
        {
            var file = Path.Combine(map.Folder, "code/a.luau");
            if (text == null) File.Delete(file);
            else File.WriteAllText(file, text);
            sources.Look();
            return sources.Problems();
        }

        Assert.Empty(After("return { x = 5 }"));
        Assert.StartsWith("code/b.luau:1: ", Assert.Single(After("return { x = at }")));
        Assert.Empty(After("return { x = 6 }"));
        Assert.Equal(["code/c.luau:1: there is no code/a.luau"], After(null));
        Assert.Empty(After("return { x = 7 }"));
        Directory.Delete(map.Folder, true);
    }

    [Fact]
    public void TwoSavesInOneMomentAreBothSeen()
    {
        var map = Repository.Map(("code/main.luau", "print(1)"));
        using var sources = new Sources(map, Repository.Names);
        var (file, time) = (Path.Combine(map.Folder, "code/main.luau"), DateTime.UtcNow);
        foreach (var text in new[] { "print(2)", "print(3)" })
        {
            File.WriteAllText(file, text);
            File.SetLastWriteTimeUtc(file, time);
            Assert.True(sources.Look());
        }

        Directory.Delete(map.Folder, true);
    }

    [Fact]
    public void AMapHasAMain()
    {
        var map = Repository.Map();
        using var sources = new Sources(map, Repository.Names);
        sources.Look();
        Assert.Contains("there is no code/main.luau", Assert.Single(sources.Problems()));
        Directory.Delete(map.Folder, true);
    }
}
