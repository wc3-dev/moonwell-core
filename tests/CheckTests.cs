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

    [Theory]
    [InlineData("KillUnt(u)", "there is no KillUnt: did you mean KillUnit?")]
    [InlineData("CreateUnit(p, 1, 0, 0, 0)", "CreateUnit is not for maps: use spawn")]
    [InlineData("GetLocalPlayer()", "GetLocalPlayer is not for maps: use show, only or ask")]
    [InlineData("BJDebugMsg('a')", "BJDebugMsg is one of Blizzard.j's: use the game's own function")]
    [InlineData("count = 5", "count is not known here: write `local count`")]
    [InlineData("scene('a', print)", "scene is only for the files in scenes/")]
    [InlineData("at(1)", "Argument count mismatch.")]
    [InlineData("KillUnit(at(0, 0))", "Expected this to be 'unit?', but got 'Point'")]
    [InlineData("give(Player(0), armor, 5)", "Expected this to be 'unit', but got 'player'")]
    [InlineData("local x = 1 +", "the end of the file was not expected")]
    [InlineData("unitType { id = 'a', from = 'b', hitPointsMaxmumBase = 5 }", "there is no field hitPointsMaxmumBase: did you mean hitPointsMaximumBase?")]
    [InlineData("spell { id = 'a', name = 'b', target = 'none', cooldwn = 5, cast = print }", "there is no field cooldwn: did you mean cooldown?")]
    [InlineData("show(p, { kind = 'TEXT', parts = { { hihg = 1 } } })", "there is no field hihg: did you mean high?")]
    [InlineData("local s: Stat<unit, number> = { name = 's', base = 0, wriet = print }", "there is no field wriet: did you mean write?")]
    [InlineData("hit(u):on(function(h) print(h.time) end)", "Type 'Wound & { plus: number, times: number }' does not have key 'time'")]
    [InlineData("died(u)", "died() does nothing by itself: call :on(body), :wait() or :ends() on it")]
    [InlineData("each(function() return near(u, 9) end)", "each() does nothing by itself: call :run(name, body) on it")]
    [InlineData("print(u + 1)", "Operator '+' could not be applied to operands of types unit")]
    [InlineData("each(function() return near(at(0, 0), 9) end, function(o) end)", "Expected this to be 'number?', but got")]
    public void AMistakeIsToldInWordsThatHelp(string code, string told)
    {
        const string Before = "local p, u = Player(0), nil :: unit?\n";
        var problems = _map.Problems(("code/a.luau", Before + code));
        Assert.Contains($"code/a.luau:2: {told}", string.Join('\n', problems));
    }

    // Where the checker can't tell a type it says so, and that is no mistake.
    [Theory]
    [InlineData("local kills = {} kills[u] = (kills[u] or 0) + 1")]
    [InlineData("local function heal(o, amount) SetWidgetLife(o, GetWidgetLife(o) + amount) end heal(u, 5)")]
    [InlineData("local function max(a, b) if a > b then return a end return b end print(max(1, 2))")]
    [InlineData("local function average(list) local sum = 0 for _, v in list do sum += v end return sum / #list end print(average({ 1 }))")]
    [InlineData("local all = {} for _, o in near(u, 9) do table.insert(all, o) end table.sort(all, function(a, b) return GetWidgetLife(a) < GetWidgetLife(b) end)")]
    [InlineData("local jobs = {} local function later(s, act) table.insert(jobs, { at = now() + s, act = act }) end later(5, function() end)")]
    [InlineData("local levels = { 100, 200 } local function need(n) return levels[n] or 5 end print(need(3))")]
    [InlineData("local T = {} T.__index = T function T.new() local s = setmetatable({}, T) s.level = 1 return s end function T:up() self.level += 1 end T.new():up()")]
    [InlineData("each(function() return { 'a' } end):run('all', function(m) print('+' .. m) end)")]
    public void WhatTheCheckerCannotTellIsNotAMistake(string code)
    {
        const string Before = "local u = spawn('hfoo', Player(0), at(0, 0))\n";
        Assert.Empty(_map.Problems(("code/a.luau", Before + code)));
    }

    // The checker compares these returns with the function around them.
    [Theory]
    [InlineData("for _, v in near(u, 9, function(o) return o ~= u end) do KillUnit(v) end")]
    [InlineData("if #near(u, 9, function(o) if o == u then return true end return false end) > 0 then print(1) end")]
    [InlineData("if u == nil then print(1) elseif #near(u, 9, function(o) return #near(o, 9, function(v) return v ~= o end) > 1 end) > 0 then print(1) end")]
    [InlineData("local function f(): number for _, v in near(u, 9, function(o) return o ~= u end) do KillUnit(v) end return 5 end f()")]
    [InlineData("local s = 'åäö' for _, v in near(u, 9, function(o) return o ~= u end) do KillUnit(v) end print(s)")]
    public void AFunctionInTheHeadOfALoopOrAnIfIsNotAMistake(string code)
    {
        const string Before = "local u = spawn('hfoo', Player(0), at(0, 0))\n";
        Assert.Empty(_map.Problems(("code/a.luau", Before + code)));
        var other = code.Replace("~= u", "+ 1").Replace("~= o", "+ 1").Replace("true", "o + 1");
        Assert.NotEmpty(_map.Problems(("code/a.luau", Before + other)));
    }

    // Each piece is checked with what the text has said before it: a boss, a hero, a spell.
    [Fact]
    public void TheCodeInTheManualAndTheReadmeHasNoProblems()
    {
        const string Spell = "return spell { id = 'A', name = '', target = 'point', cast = print }";
        const string Before = """
            local spot, player, back = at(0, 0), Player(0), "Back.blp"
            local boss, hero = spawn("ogru", player, spot), spawn("Hpal", player, spot)
            local campfire = spot
            local skyfall = require "skyfall"
            """;
        var texts = Repository.Text("manual.md") + Repository.Text("README.md");
        var pieces = Piece().Matches(texts).Select(m => m.Groups[1].Value);
        Assert.InRange(pieces.Count(), 10, 30);
        foreach (var piece in pieces)
        {
            var folder = piece.StartsWith("scene(") ? "scenes" : "code";
            var code = piece.StartsWith("sees") ? $"show(player, {{\n{piece}}})" : piece;
            Assert.Empty(_map.Problems(
                ("code/skyfall.luau", Spell), ($"{folder}/a.luau", $"{Before}\n{code}")));
        }
    }

    [GeneratedRegex("```lua\n(.*?)```", RegexOptions.Singleline)]
    private static partial Regex Piece();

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
