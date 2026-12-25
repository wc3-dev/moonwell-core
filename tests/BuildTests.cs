using System.Text;
using System.Text.RegularExpressions;
using MirrorImaged.Lua;
using Mw.Code;
using War3Net.IO.Mpq;
using Xunit;

namespace Mw.Tests;

/// <summary>What the tool writes into a map.</summary>
public sealed class BuildTests
{
    private const string Bear = """
        return object.unit { id = "n000", from = "nbld", name = "Bear", hitPointsMaximumBase = 900 }
        """;

    private const string Fire = """
        return object.ability { id = "A000", from = "ANfs", levels = 2, manaCost = { 10, 20 } }
        """;

    // Writes a map with these files, and gives those that are in it.
    private static Dictionary<string, byte[]> Write(
        Kind kind, params (string File, string Text)[] files)
    {
        var project = Repository.Map([("code/main.luau", "print(1)"), .. files]);
        using var sources = new Sources(project, Repository.Names);
        try
        {
            sources.Look();
            Assert.Empty(sources.Problems());
            var file = Path.Combine(project.Folder, "written.w3x");
            new Build(project, sources, Repository.Names).Write(file, kind);
            using var map = MpqArchive.Open(file);
            return new[] { "war3map.lua", "war3map.w3u", "war3map.w3a", "war3map.w3i" }
                .Where(map.FileExists).ToDictionary(n => n, n =>
                {
                    using var stream = map.OpenFile(n);
                    var bytes = new MemoryStream();
                    stream.CopyTo(bytes);
                    return bytes.ToArray();
                });
        }
        finally
        {
            Directory.Delete(project.Folder, true);
        }
    }

    private static string Text(byte[] bytes) => Encoding.Latin1.GetString(bytes);

    [Fact]
    public void ACoreThatIsNotThereIsTold()
    {
        var problem = Assert.Throws<Problem>(() =>
            Repository.Map(("mw.json", """{ "core": "./nowhere" }""")));
        Assert.StartsWith("mw.json: there is no core in ", problem.Message);
    }

    [Fact]
    public void AFinishedMapHasTheCodeAndNothingOfTheTool()
    {
        var scene = ("scenes/a.luau", "scene('a', function() end)");
        var (bear, fire) = (("code/bear.luau", Bear), ("code/fire.luau", Fire));
        var lua = Text(Write(Kind.Finished, bear, fire, scene)["war3map.lua"]);
        Assert.Contains("mw.files['code/bear.luau']", lua);
        Assert.Contains("mw.finished = true", lua);
        Assert.DoesNotContain("scenes/a.luau", lua);
        Assert.DoesNotContain("tool/link.luau", lua);
        var worked = Text(Write(Kind.Played, scene)["war3map.lua"]);
        Assert.Contains("mw.files['scenes/a.luau']", worked);
        Assert.Contains("mw.finished = false", worked);
        Assert.Contains("tool/link.luau", worked);
    }

    // A map has the modules that its files require, those that these require, and no others.
    [Fact]
    public void AMapHasTheModulesThatItRequires()
    {
        string Lua(string code) =>
            Text(Write(Kind.Finished, ("code/a.luau", code))["war3map.lua"]);
        Assert.DoesNotContain("mw.files['@", Lua("return 5"));
        var units = Lua("return require '@units'");
        Assert.Contains("mw.files['@units/init.luau']", units);
        Assert.Contains("mw.files['@world/init.luau']", units);
        Assert.DoesNotContain("mw.files['@places", units);
    }

    // A function that the game keeps holds the whole map that it is from.
    [Fact]
    public void ASaveLeavesNothingInTheGameOfTheMapBefore()
    {
        const string Listens = """
            local died = event("died", EVENT_PLAYER_UNIT_DEATH, function() return 1 end)
            local typed = event("typed", function() end, function() return 1 end)
            detach("a", function() died():on(print) end)
            detach("b", function() typed():wait() end)
            """;
        const string Counts = """
            left = {}
            for make, take in pairs { CreateTimer = "DestroyTimer",
              CreateTrigger = "DestroyTrigger", Condition = "DestroyCondition" } do
              left[make] = 0
              _G[make] = function() left[make] = left[make] + 1 return {} end
              _G[take] = function() left[make] = left[make] - 1 end
            end
            """;
        const string Left =
            "left.CreateTimer .. ' ' .. left.CreateTrigger .. ' ' .. left.Condition";
        var left = AfterSaves(Counts, Left, ("code/a.luau", Listens));
        Assert.Matches("^[1-9]+ [1-9]+ [1-9]+$", (string)left[0]!);
        Assert.Equal([left[0], left[0], left[0], left[0]], left);
    }

    // Opens a map in a game that is made up, and gives what this is after each of four saves.
    private static object?[] AfterSaves(
        string game, string what, params (string File, string Text)[] files)
    {
        const string Saves = """
            started, saves = {}, 0
            setmetatable(_G, { __index = function(_, name) -- blizzard.j's
              return name:find("^%u") and function() end or nil
            end })
            function TimerStart(_, _, _, act) started[#started + 1] = act end
            function Preloader() -- the tool's message: that a file was saved
              saves = saves + 1
              tooltip = saves .. "|local mw = ... mw.play(" .. saves .. ")"
            end
            tooltip = "Blizzard"
            function BlzGetAbilityTooltip() return tooltip end
            function BlzSetAbilityTooltip(_, text) tooltip = text end
            """;
        using var lua = new LuaState();
        lua["nothing"] = new LuaHandle("handle", 1, 1, false);
        lua.Run(Objects.Empty(Repository.Names.Natives), "natives");
        lua.Run($"{Saves}\n{game}", "game");
        lua.Run(Text(Write(Kind.Played, files)["war3map.lua"]), "map");
        lua.Run("main() started[1]() looks = started[2]", "opens");
        var after = new object?[4];
        foreach (ref var one in after.AsSpan()) one = lua.Run($"looks() return {what}", "look")[0];
        Assert.Equal([4, "Blizzard"], lua.Run("return saves, tooltip", "saves"));
        return after;
    }

    // What code has done to the World Editor's variables and trees is undone too.
    [Fact]
    public void ASaveStartsOverWithWhatTheWorldEditorMade()
    {
        const string Script = """
            udg_Names = {}
            udg_Score = 0
            udg_Boss = nil
            function main() udg_Names[1], udg_Score = "Uther", 5 end
            """;
        const string Trees = """
            trees, tree = { "one" }, nil
            function EnumDestructablesInRect(_, _, act)
              for _, one in ipairs { table.unpack(trees) } do tree = one act() end
            end
            function GetEnumDestructable() return tree end
            function GetWidgetLife() return 1 end
            function CreateDestructable() trees[#trees + 1] = "more" .. #trees return trees end
            function RemoveDestructable(gone)
              for i, one in ipairs(trees) do if one == gone then table.remove(trees, i) end end
            end
            """;
        const string Code = """
            print(#udg_Names, udg_Score, udg_Boss)
            udg_Names[#udg_Names + 1] = "Arthas"
            udg_Names[1] = "Jaina"
            udg_Score = udg_Score + 1
            udg_Boss = udg_Boss == nil
            CreateDestructable(1, 100, 100, 0, 1, 0)
            """;
        const string What = "table.concat({ udg_Names[1], #udg_Names, udg_Score, "
            + "tostring(udg_Boss), table.concat(trees, ' ') }, ' ')";
        Assert.Equal(Enumerable.Repeat("Jaina 2 6 true one more1", 4), AfterSaves(Trees, What,
            ("map.w3x/war3map.lua", Script), ("code/a.luau", Code)));
    }

    // `mw play` looks at this before it closes the open game.
    [Fact]
    public void TwoUnitsWithOneIdAreToldBeforeAnythingIsWritten()
    {
        var map = Repository.Map(
            ("code/main.luau", ""), ("code/a.luau", Bear), ("code/b.luau", Bear));
        using var sources = new Sources(map, Repository.Names);
        sources.Look();
        var build = new Build(map, sources, Repository.Names);
        Assert.Contains("n000", Assert.Throws<Problem>(build.Try).Message);
        File.Delete(Path.Combine(map.Folder, "code/b.luau"));
        sources.Look();
        build.Try();
        Directory.Delete(map.Folder, true);
    }

    // What a module gives a map is made as the files are loaded, with the code that the map has.
    [Fact]
    public void AModuleCanMakeObjectData()
    {
        const string Bolt = "{ id = 'A001', name = 'Bolt', target = 'unit', cast = print }";
        var map = Write(
            Kind.Finished, ("code/a.luau", $"return require('@world').spell {Bolt}"));
        Assert.Contains("ANclA001", Text(map["war3map.w3a"]));
        Assert.Contains("Bolt", Text(map["war3map.w3a"]));
    }

    // The map's files are loaded without the game to find the object data: they may do all that a
    // file does as it is loaded in the game.
    [Fact]
    public void AFileMayDoAnythingAsItIsLoaded()
    {
        const string Rules = """
            print("rules are loaded", math.random(3), math.random(1, 6), GetRandomInt(1, 2))
            local camps = { [gg_rct_Camp] = "the camp" }
            own(gg_rct_Camp, RemoveRect)
            run("short", function() run("ends with it", function() wait(1) end) end)
            return camps
            """;
        var map = Write(Kind.Finished, ("code/rules.luau", Rules), ("code/it's.luau", Bear),
            ("code/uses.luau", "return require \"it's\""),
            ("map.w3x/war3map.lua", "gg_rct_Camp = nil\nfunction main() end"));
        Assert.Contains("nbldn000", Text(map["war3map.w3u"]));
    }

    // So with the World Editor's variables, which have their first values by then. It writes what a
    // function does without blanks before it, also in triggers, which have not run yet.
    [Fact]
    public void AFileMayReadTheWorldEditorsVariablesAsItIsLoaded()
    {
        const string Script = """
            udg_Score = 0
            udg_Names = __jarray("")
            udg_Boss = nil
            udg_All = nil
            gg_snd_Horn = nil
            function InitGlobals()
            local i = 0
            udg_All = GetPlayersAll()
            i = 0
            while (true) do
            if ((i > 1)) then break end
            udg_Names[i] = "Uther"
            i = i + 1
            end
            udg_Score = 5
            end

            function Trig_Boss_Actions()
            udg_Boss = GroupPickRandomUnit(GetUnitsInRectAll(GetPlayableMapRect()))
            udg_Score = (udg_Score + GetHeroLevel(udg_Boss))
            if (udg_Score > 9) then
            udg_Score = 0
            end
            end

            function main()
            InitGlobals()
            end
            """;
        const string Reads = """
            local score, first, none = udg_Score * 2, udg_Names[1]:upper(), udg_Names[2]:upper()
            if score ~= 10 then error(score) end
            local things = { [udg_Boss] = "boss", [udg_All] = "all", [gg_snd_Horn] = "horn" }
            return { first = first, none = none, things = things }
            """;
        var map = Write(Kind.Finished, ("code/reads.luau", Reads), ("code/bear.luau", Bear),
            ("map.w3x/war3map.lua", Script));
        Assert.Contains("nbldn000", Text(map["war3map.w3u"]));
    }

    [Theory]
    [InlineData("local names = { 'Ash', 'Birch' } return names[GetRandomInt(1, #names)]:upper()")]
    [InlineData("local a, b = math.random(1, 3), 0 repeat b = math.random(1, 3) until b ~= a return b")]
    [InlineData("local x = 1 repeat x = GetRandomReal(0, 1) until x > 0.5 and x < 0.9 return x")]
    [InlineData("local r = GetWorldBounds() return 100 // (GetRectMaxX(r) - GetRectMinX(r))")]
    [InlineData("return assert(GetObjectName(FourCC('hfoo')):match('%a+')):upper()")]
    public void AFileMayRollAndMeasureAsItIsLoaded(string code) => Assert.Contains("nbldn000",
        Text(Write(Kind.Finished, ("code/x.luau", code), ("code/bear.luau", Bear))["war3map.w3u"]));

    [Fact]
    public void ObjectDataIsWritten()
    {
        var map = Write(Kind.Finished, ("code/bear.luau", Bear), ("code/fire.luau", Fire));
        // the format 3, nothing of the game's changed, one new unit with one set of two changes
        int[] head = [3, 0, 1];
        var bytes = head.SelectMany(BitConverter.GetBytes)
            .Concat(Encoding.Latin1.GetBytes("nbldn000"))
            .Concat(new[] { 1, 0, 2 }.SelectMany(BitConverter.GetBytes))
            .Concat(Encoding.Latin1.GetBytes("uhpm")).Concat(new byte[4])
            .Concat(BitConverter.GetBytes(900)).Concat(new byte[4])
            .Concat(Encoding.Latin1.GetBytes("unam")).Concat(BitConverter.GetBytes(3))
            .Concat(Encoding.Latin1.GetBytes("Bear\0")).Concat(new byte[4]);
        Assert.Equal(bytes, map["war3map.w3u"]);
        Assert.Contains("ANfsA000", Text(map["war3map.w3a"]));
    }

    [Theory]
    [InlineData("return object.item { id = 'n000', from = 'ratc', name = 'Ring' }", "have the same id, n000")]
    [InlineData("return object.item { id = 'n0', from = 'ratc' }", "\"n0\" is not a code of four letters and digits")]
    [InlineData("return object.item { id = 'I000', from = 'ratc', level = 1.5 }", "level takes whole numbers, not 1.5")]
    [InlineData("error('no') return 1", "code/other.luau:1: no")]
    [InlineData("local d: any = { from = 'ratc' } return object.item(d)", "object.item needs data with an id, a text (in code/other.luau)")]
    [InlineData("local d: any = { id = 'I000', from = 'ratc', 5 } return object.item(d)", "there is no field 1")]
    [InlineData("local d: any = { id = 'I000', from = 'ratc', name = 5 } return object.item(d)", "\"I000\": name takes a string, not 5")]
    [InlineData("local d: any = { id = 'I000', from = 'ratc', level = '9' } return object.item(d)", "level takes a number, not 9")]
    [InlineData("return object.unit { id = 'n001', from = 'n000' }", "\"n001\": n000 is one of the map's own")]
    [InlineData("return object.unit { id = 'n001', from = 'n001' }", "\"n001\": n001 is one of the map's own")]
    [InlineData("return object.unit { id = 'h001', from = 'Hpal' }", "\"h001\": Hpal is a hero: a capital makes one")]
    [InlineData("return object.unit { id = 'H001', from = 'hfoo' }", "\"H001\": hfoo is no hero: a capital makes one")]
    [InlineData("return object.unit { id = 'n001\\n', from = 'nbld' }", "is not a code of four letters and digits")]
    [InlineData("local u = object.unit { id = 'n1', from = 'nbld' } return FourCC(u.id)", "\"n1\" is not a code of four letters and digits")]
    [InlineData("return object.unit({ id = 'n001', from = 'nbld' }, { 'defenceBase' })", "\"n001\": there is no field defenceBase")]
    [InlineData("local d: any = { id = 'A001', from = 'ANcl', levels = 'x' } return object.ability(d)", "levels takes a number, not x")]
    [InlineData("local d: any = { id = 'A001', from = 'ANcl', manaCost = { a = 1 } } return object.ability(d)", "A001: manaCost has no level a")]
    public void AMistakeInObjectDataIsTold(string code, string told)
    {
        var problem = Assert.Throws<Problem>(() =>
            Write(Kind.Finished, ("code/bear.luau", Bear), ("code/other.luau", code)));
        Assert.Contains(told, problem.Message);
    }

    // One level after the other, also where a list leaves one out.
    [Fact]
    public void AListForTheLevelsMayHaveHoles()
    {
        var map = Write(Kind.Finished, ("code/fire.luau",
            "return object.ability { id = 'A000', from = 'ANfs', manaCost = { 75, nil, 90 } }"));
        var mana = Text(map["war3map.w3a"]).Split("amcs")[1..].Select(m => ((int)m[4], (int)m[12]));
        Assert.Equal([(1, 75), (3, 90)], mana);
    }

    [Fact]
    public void AFieldWithAShortCodeHasFourBytesToo() => Assert.Contains("Crs\0\u0002",
        Text(Write(Kind.Finished, ("code/curse.luau", "return object.ability "
            + "{ id = 'A000', from = 'Acrs', chanceToMiss_Crs = 0.5 }"))["war3map.w3a"]));

    // The game makes no difference between War3Map.w3u and war3map.w3u.
    [Fact]
    public void AFileOfTheMapMayHaveCapitals()
    {
        const string Empty = "\u0002\0\0\0\0\0\0\0\0\0\0\0"; // one that changes nothing
        var map = Write(Kind.Finished, ("code/bear.luau", Bear),
            ("map.w3x/war3map.lua", "function main() end"), ("map.w3x/War3Map.w3u", Empty));
        Assert.Contains("nbldn000", Text(map["war3map.w3u"]));
    }

    [Fact]
    public void ObjectsAreAddedBehindTheWorldEditors()
    {
        var first = new ObjectFile(null, true);
        var mana = new Change("amcs", false, 1, 0, 5);
        var range = new Change("aran", true, 1, 0, 2.5f);
        first.Add("AHhb", "A000", [mana, range]);
        var both = new ObjectFile(first.Bytes(), true);
        Assert.True(both.Has("A000") && !both.Has("A001") && !both.Has("AHhb"));
        both.Add("AHhb", "A001", [new Change("atp1", false, 1, 0, "A text")]);
        var bytes = both.Bytes();
        Assert.Equal(first.Bytes()[12..], bytes[12..first.Bytes().Length]);
        Assert.Equal(2, BitConverter.ToInt32(bytes, 8));
        Assert.True(new ObjectFile(bytes, true).Has("A001"));
    }
}
