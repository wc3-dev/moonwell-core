using System.Diagnostics;
using System.Reflection;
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
        const string Before = "local World = require \"@world\" "
            + "local alive, armor, at, died = World.alive, World.armor, World.at, World.died "
            + "local distance, effect, hit = World.distance, World.effect, World.hit "
            + "local hurt, near, paused, place = World.hurt, World.near, World.paused, World.of "
            + "local spawn, speed = World.spawn, World.speed "
            + "local spell, teach = World.spell, World.teach "
            + "local u = spawn(\"hfoo\", Player(0), at(0, 0))\n";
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

    // The checker has nothing against more locals than the game's Lua can hold.
    [Fact]
    public void WhatTheGamesLuaCantReadIsTold()
    {
        var many = Enumerable.Range(0, 201).Select(i => $"local a{i} = {i}\n");
        foreach (var (code, told) in new[]
        {
            ($"{string.Concat(many)}return a200", "code/a.luau:201: too many local variables"),
            ("print(\"\\400\")", "code/a.luau:1: decimal escape too large near"),
        })
        {
            Assert.StartsWith(told, Assert.Single(_map.Problems(("code/a.luau", code))));
        }
    }

    [Fact]
    public void WhatAnEditorPutsBesideAFileIsNoCode() =>
        Assert.Empty(_map.Problems(("code/.#a.luau", "user@host.1234:1700000000")));

    [Fact]
    public void APathFromTheFileItselfIsTold() => Assert.Equal(
        ["code/a.luau:1: require \"./b\": write its name from code/ on"],
        _map.Problems(("code/a.luau", "return require \"./b\""), ("code/b.luau", "return 1")));

    [Fact]
    public void AFunctionThatIsWrittenLaterChangesNothingInOtherFiles() => Assert.Empty(
        _map.Problems(
            ("code/a.luau", "local h = { { n = 1 }, { n = 2 } } h[1].level = 5 print(h[1].level)"),
            ("code/b.luau", "local g local function f() g() end function g() end f()")));

    [Fact]
    public void AMistakeInAFunctionIsToldOnce() => Assert.Equal(
        ["code/a.luau:2: this can be nil: check it first, or write `or` and another value"],
        _map.Problems(("code/a.luau", "local function f(s)\nreturn tonumber(s) + 1\nend\n"
            + "print(f('1'))\nlocal n = f('2') print(n)")));

    // It would stop the checker, if that didn't know that `u` can be anything.
    [Fact]
    public void AListByAnythingCanBeUsedFromOtherFiles()
    {
        const string All = """
            local all, m = {}, {}
            function m.tell(u, name)
              all[u] = { name = name }
              atEnd(function() all[u] = nil end)
            end
            function m.of(u) return all[u] end
            return m
            """;
        Assert.Empty(_map.Problems(("code/a.luau", All), ("code/b.luau", "return require 'a'"),
            ("code/c.luau", "local b = require 'b' b.tell('x', 'y') print(b.of('x').name)"),
            ("code/d.luau", "print(require 'c')")));
    }

    // Each piece is checked with what the text has said before it: a boss, a hero, a player.
    [Fact]
    public void TheCodeInTheManualAndTheReadmeHasNoProblems()
    {
        const string Before = """
            local player, boss, hero = Player(0), GetTriggerUnit(), GetAttacker()
            local FLAMES, BLOOD, wounded = "flames.mdl", "blood.mdl", { hero }
            local armor: Stat<unit, number> = { name = "armor", base = 0 }
            local died: Event<unit> = event("died")
            """;
        var texts = Repository.Text("manual.md") + Repository.Text("README.md");
        var pieces = Piece().Matches(texts).Select(m => m.Groups[1].Value);
        Assert.InRange(pieces.Count(), 8, 30);
        foreach (var piece in pieces)
        {
            var folder = piece.StartsWith("scene(") ? "scenes" : "code";
            Assert.Empty(_map.Problems(($"{folder}/a.luau", $"{Before}\n{piece}")));
        }
    }

    [GeneratedRegex("```lua\n(.*?)```", RegexOptions.Singleline)]
    private static partial Regex Piece();

    [Fact]
    public void WhatIsDrawnInTheWorldEditorHasItsNameThere()
    {
        const string Script = "gg_rct_Camp = nil\ngg_unit_hfoo_0001 = nil\nudg_Score = 0\n"
            + "function main() end";
        var map = Repository.Map(("map.w3x/war3map.lua", Script), ("code/main.luau", """
            print(GetRectCenterX(gg_rct_Camp), GetUnitName(gg_unit_hfoo_0001))
            print(GetRectCenterX(gg_rct_Campp), GetUnitName(gg_rct_Camp))
            """));
        using var sources = new Sources(map, Repository.Names);
        sources.Look();
        Assert.Equal([
            "code/main.luau:2: there is no gg_rct_Campp: did you mean gg_rct_Camp?",
            "code/main.luau:2: Expected this to be 'unit?', but got 'rect'",
        ], sources.Problems());
        // one that is drawn while the session is open
        var (code, script) = (Path.Combine(map.Folder, "code/main.luau"),
            Path.Combine(map.Folder, "map.w3x/war3map.lua"));
        File.WriteAllText(code, "print(GetRectCenterX(gg_rct_Arena), udg_Score + 1)");
        sources.Look();
        Assert.StartsWith("code/main.luau:1: there is no gg_rct_Arena", sources.Problems()[0]);
        File.WriteAllText(script, "gg_rct_Arena = nil\n" + Script);
        Assert.True(sources.Look());
        Assert.Empty(sources.Problems());
        Directory.Delete(map.Folder, true);
    }

    [Fact]
    public void AVariableOfTheWorldEditorsCanBeSet()
    {
        var map = Repository.Map(("map.w3x/war3map.lua", "udg_Score = 0\nfunction main() end"),
            ("code/main.luau", "udg_Score = 7 udg_Score += 1 udg_Scoer = 8"));
        using var sources = new Sources(map, Repository.Names);
        sources.Look();
        Assert.Equal(["code/main.luau:1: there is no udg_Scoer: did you mean udg_Score?"],
            sources.Problems());
        Directory.Delete(map.Folder, true);
    }

    [Theory]
    [InlineData("code/a.luau", "return require 'main'")]
    [InlineData("scenes/a.luau", "print(require(\"main\"))")]
    public void NothingRequiresMain(string file, string code) => Assert.Equal(
        [$"{file}:1: main.luau plays the map: put this in a file of its own"],
        _map.Problems((file, code)));

    // What mw.json says can change while the map is open. A mistake in it changes nothing.
    [Fact]
    public void AnotherFolderForTheModulesCountsAtOnce()
    {
        var map = Repository.Map(("code/main.luau", "print(require '@mine')"));
        using var sources = new Sources(map, Repository.Names);
        sources.Look();
        Assert.StartsWith("code/main.luau:1: there is no module @mine in ",
            Assert.Single(sources.Problems()));
        Directory.CreateDirectory(Path.Combine(map.Folder, "elsewhere/mine"));
        File.WriteAllText(Path.Combine(map.Folder, "elsewhere/mine/init.luau"), "return 5");
        Repository.Change(map, "modules", "elsewhere");
        Assert.True(sources.Look());
        Assert.Empty(sources.Problems());
        Repository.Change(map, "map", "nowhere");
        var problem = Assert.Throws<Problem>(() => sources.Look());
        Assert.StartsWith("there is no nowhere", problem.Message);
        Assert.True(Directory.Exists(map.Map));
        Repository.Change(map, "map", map.Map);
        File.WriteAllText(Path.Combine(map.Folder, "code/main.luau"), "print(require '@yours')");
        sources.Look();
        Assert.Matches("there is no module @yours in .*elsewhere: ", sources.Problems()[0]);
        Directory.Delete(map.Folder, true);
    }

    // The core's own files are checked only where the core is worked on.
    [Fact]
    public void AnotherCoreCountsAtOnce()
    {
        var map = Repository.Map(("code/main.luau", "print(1)"));
        using var sources = new Sources(map, Repository.Names);
        var own = Path.GetRelativePath(map.Folder, map.Core);
        foreach (var core in new[] { own, Project.Version, own })
        {
            Repository.Change(map, "core", core);
            sources.Look();
            Assert.Empty(sources.Problems());
        }

        Directory.Delete(map.Folder, true);
    }

    [Fact]
    public void ObjectDataBelongsInAFileOfItsOwn()
    {
        const string Code = "local a = object.unit { id = 'h000', from = 'hfoo' } print(a)";
        Assert.Empty(_map.Problems(("code/a.luau", Code)));
        var told = _map.Problems(("code/main.luau", Code), ("scenes/a.luau", Code));
        Assert.Equal(2, told.Count);
        Assert.All(told, t => Assert.Contains("object data belongs in another file of code/", t));
        Assert.Empty(_map.Problems(("code/main.luau", "print(object.open('h000'))")));
        _map.Problems(("code/main.luau", "print(1)"));
    }

    [Theory]
    [InlineData("local W = require '@world' print(W.near(CreateUnit(Player(0), 1, 0, 0, 0), 9))", "CreateUnit is @world's: use World.spawn")]
    [InlineData("local W = require '@world' W.died()", "W.died() does nothing by itself: call :on(body), :wait() or :ends() on it")]
    [InlineData("local W = require '@world' print(W.neer)", "there is no field neer: did you mean near?")]
    [InlineData("print(require '@places/helper'.helped)", "there is no field helped: did you mean helps?")]
    [InlineData("print(require '@nothing')", "there is no module @nothing in ")]
    [InlineData("print(require '@wrold')", "there is no module @wrold: did you mean @world?")]
    [InlineData("print(require '@World')", "there is no module @World: did you mean @world?")]
    [InlineData("print(require '@world/more')", "there is no world/more.luau in the modules")]
    public void AModuleIsUsedByItsName(string code, string told)
    {
        const string Right = "print(require '@world'.at(1, 2), CreateItem(1, 0, 0))";
        Assert.Empty(_map.Problems(("code/a.luau", Right)));
        Assert.Empty(_map.Problems(("code/a.luau", "print(CreateUnit(Player(0), 1, 0, 0, 0))")));
        var one = Assert.Single(_map.Problems(("code/a.luau", code)));
        Assert.StartsWith("code/a.luau:1: " + told, one);
    }

    [Fact]
    public void TwoModulesThatTakeOverTheSameAreRefused()
    {
        var map = Repository.Map(("code/main.luau", "print(require '@other', require '@world')"));
        using var sources = new Sources(map, Repository.Names);
        sources.Look();
        var told = Assert.Single(sources.Problems());
        Assert.Contains("both take over CreateUnit: a map can have one of them", told);
        File.WriteAllText(Path.Combine(map.Folder, "code/main.luau"), "print(require '@world')");
        sources.Look();
        Assert.Empty(sources.Problems());
        Directory.Delete(map.Folder, true);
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
        Assert.StartsWith("code/b.luau:1: ", Assert.Single(After("return { x = now }")));
        Assert.Empty(After("return { x = 6 }"));
        Assert.Equal(["code/c.luau:1: there is no code/a.luau"], After(null));
        Assert.Empty(After("return { x = 7 }"));
        Directory.Delete(map.Folder, true);
    }

    // What is told of a file can change with another one that it does not even require.
    [Fact]
    public void ASessionThatStaysOpenTellsWhatANewOneDoes()
    {
        var map = Repository.Map(
            ("code/main.luau", "print(1)"), ("code/b.luau", "return 1"),
            ("code/a.luau", "local t = setmetatable({}, { x = 1 }) "
                + "print(t.near, CreateUnit(Player(0), 1, 0, 0, 0))"));
        using var open = new Sources(map, Repository.Names);
        void Same(string? text, int count)
        {
            var file = Path.Combine(map.Folder, "code/b.luau");
            if (text == null) File.Delete(file);
            else File.WriteAllText(file, text);
            open.Look();
            using var fresh = new Sources(map, Repository.Names);
            fresh.Look();
            var told = open.Problems();
            Assert.Equal(fresh.Problems(), told);
            Assert.Equal(count, told.Count);
        }

        Same("return 1", 1);
        Same("return { near = 1 }", 0);
        Same("return require '@world'", 1);
        Same(null, 1);
        Directory.Delete(map.Folder, true);
    }

    [Fact]
    public void ACheckerThatHasEndedIsStartedAgain()
    {
        static T Of<T>(object from, string field) => (T)from.GetType()
            .GetField(field, BindingFlags.NonPublic | BindingFlags.Instance)!.GetValue(from)!;
        var map = Repository.Map(("code/main.luau", "print(1)"));
        using var sources = new Sources(map, Repository.Names);
        sources.Look();
        Assert.Empty(sources.Problems());
        var node = Of<Process>(Of<Checker>(sources, "_checker"), "_node");
        node.Kill();
        node.WaitForExit();
        File.WriteAllText(Path.Combine(map.Folder, "code/main.luau"), "print(x)");
        sources.Look();
        Assert.Equal(["code/main.luau:1: there is no x"], sources.Problems());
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
    public void AGameLoadedFromASaveIsGivenAllThatChanged()
    {
        var map = Repository.Map(("code/main.luau", ""), ("code/a.luau", ""), ("code/b.luau", ""));
        using var sources = new Sources(map, Repository.Names);
        sources.Look();
        sources.Opened();
        IEnumerable<string> After(string file, bool loaded)
        {
            File.WriteAllText(Path.Combine(map.Folder, file), "return 5");
            sources.Look();
            return sources.Take(loaded).Keys.Order();
        }

        Assert.Equal(["code/a.luau"], After("code/a.luau", false));
        Assert.Equal(["code/a.luau", "code/b.luau"], After("code/b.luau", true));
        Directory.Delete(map.Folder, true);
    }

    // What `mw do` is given: a value or a few lines.
    [Theory]
    [InlineData("1 -- one", "")]
    [InlineData("1, 'a'", "")]
    [InlineData("local x = 1\nreturn x -- one", "")]
    [InlineData("print(1) -- one", "")]
    [InlineData("nowhere", "there is no nowhere")]
    public void CodeForTheOpenGameIsRead(string code, string told)
    {
        var (lua, problems) = _map.Sources.Try(code);
        Assert.Equal(told, string.Join('|', problems));
        using var state = new MirrorImaged.Lua.LuaState();
        if (told == "") state.Run(lua, "do");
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
