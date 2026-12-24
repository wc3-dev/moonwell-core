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
            left, started, saves = {}, {}, 0
            for make, take in pairs { CreateTimer = "DestroyTimer",
              CreateTrigger = "DestroyTrigger", Condition = "DestroyCondition" } do
              left[make] = 0
              _G[make] = function() left[make] = left[make] + 1 return {} end
              _G[take] = function() left[make] = left[make] - 1 end
            end
            setmetatable(_G, { __index = function(_, name) -- blizzard.j's
              return name:find("^%u") and function() end or nil
            end })
            function TimerStart(_, _, _, act) started[#started + 1] = act end
            function BlzGetAbilityTooltip() -- the tool's message: that a file was saved
              saves = saves + 1
              return saves .. "|local mw = ... mw.play(" .. saves .. ")"
            end
            """;
        using var lua = new LuaState();
        lua["nothing"] = new LuaHandle("handle", 1, 1, false);
        lua.Run(Objects.Empty(Repository.Names.Natives), "natives");
        lua.Run(Counts, "counts");
        lua.Run(Text(Write(Kind.Played, ("code/a.luau", Listens))["war3map.lua"]), "map");
        lua.Run("main() started[1]() looks = started[2]", "opens");
        string Left() => (string)lua.Run("""
            looks()
            return left.CreateTimer .. " " .. left.CreateTrigger .. " " .. left.Condition
            """, "left")[0]!;
        var first = Left();
        Assert.Matches("^[1-9]+ [1-9]+ [1-9]+$", first);
        Assert.Equal([first, first, first], [Left(), Left(), Left()]);
        Assert.Equal(4, lua.Run("return saves", "saves")[0]);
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
    [InlineData("return '\\400'", "code/other.luau:1: ")]
    public void AMistakeInObjectDataIsTold(string code, string told)
    {
        var problem = Assert.Throws<Problem>(() =>
            Write(Kind.Finished, ("code/bear.luau", Bear), ("code/other.luau", code)));
        Assert.Contains(told, problem.Message);
    }

    [Fact]
    public void ObjectsAreAddedBehindTheWorldEditors()
    {
        var first = new ObjectFile(null, true);
        var mana = new Change("amcs", false, 1, 0, 5);
        var range = new Change("aran", true, 1, 0, 2.5f);
        Assert.True(first.Add("AHhb", "A000", [mana, range]));
        var both = new ObjectFile(first.Bytes(), true);
        Assert.False(both.Add("AHhb", "A000", []));
        Assert.True(both.Add("AHhb", "A001", [new Change("atp1", false, 1, 0, "A text")]));
        var bytes = both.Bytes();
        Assert.Equal(first.Bytes()[12..], bytes[12..first.Bytes().Length]);
        Assert.Equal(2, BitConverter.ToInt32(bytes, 8));
        Assert.False(new ObjectFile(bytes, true).Add("AHhb", "A001", []));
    }
}
