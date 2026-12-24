using MirrorImaged.Lua;
using Mw.Code;
using Xunit;

namespace Mw.Tests;

/// <summary>
/// The core as it plays in the game's Lua, with a game that is made up: its functions do nothing,
/// but for a clock that is moved on by hand and a group with one unit in it.
/// </summary>
public sealed class CoreTests
{
    private const string Game = """
        said, clocks = {}, {}
        function TimerStart(_, seconds, _, act) if seconds == 0.02 then clocks[1] = act end end
        function ForGroup(_, act) act() end
        function GetPlayerSlotState() return PLAYER_SLOT_STATE_PLAYING end
        function GetLocalPlayer() return nothing end
        function BlzSendSyncData(_, text) sent = sent or {} sent[#sent + 1] = text end
        function CreateTrigger() return {} end
        function TriggerAddCondition(t, act) if t.hears then answers = act end end
        function Condition(act) return act end
        function BlzTriggerRegisterPlayerSyncEvent(t) t.hears = true end
        function BlzGetTriggerSyncData() return table.remove(sent, 1) end
        mw.tell = function(text) said[#said + 1] = text end
        """;

    // Plays a map's files for some seconds, main.luau last, and gives what it said.
    private static string[] Play(double seconds, params (string File, string Text)[] files) =>
        Play($"mw.main() for _ = 1, {seconds / 0.02:0} do clocks[1]() end", files);

    private static string[] Play(string lua, (string File, string Text)[] files)
    {
        var all = Repository.Files("core", ".luau").Concat(Repository.Files("tool/lua", ".luau")
            .Select(f => (f.Name.Replace("tool/lua/", "tool/"), f.Text))).Concat(files);
        var table = all.Select(f => $"['{f.Item1}'] = "
            + Build.Quote(Luau.Read(f.Item1, f.Item2, f.Item1 == "code/main.luau").Lua));
        var natives = new[] { "changes", "own", "private" }
            .Select(k => $"{k} = '{Repository.Names.Lists[k]}'");
        using var state = new LuaState();
        state["nothing"] = new LuaHandle("handle", 1, 1, false);
        state.Run(Objects.Empty(Repository.Names.Natives), "natives");
        state.Run($$"""
            mw = { files = { {{string.Join(", ", table)}} }, natives = { {{string.Join(", ",
                natives)}} } }
            {{Game}}
            for _, name in ipairs { "loops", "boot", "scenes" } do
              load(mw.files["tool/" .. name .. ".luau"], "=tool/" .. name .. ".luau")(mw)
            end
            """, "game");
        state.Run(lua, "play");
        var said = (string)state.Run("return table.concat(said, '\\0')", "said")[0]!;
        return said == "" ? [] : said.Split('\0');
    }

    // A scene that is cut short, or goes wrong as it is cleaned up, has not gone well.
    [Fact]
    public void AScenePlaysToItsEnd()
    {
        const string Scenes = """
            scene("well", function() wait(0.1) check("yes", true) end)
            scene("half", function() local s = event("s", nil, nil, function() return 1 end)
              s(1):ends() check("never", false) end)
            scene("late", function() atEnd(function() error("no", 0) end) end)
            """;
        var said = Play("""
            mw.again = mw.fresh
            function mw.answer(id, text) mw.tell(id .. ": " .. text:sub(1, 5)) end
            os.clock = function() return 0 end
            mw.scenes(7, "tools")
            for _ = 1, 100 do mw.step() if clocks[1] then clocks[1]() end end
            """, [("code/main.luau", ""), ("scenes/tools.luau", "require 'more' " + Scenes),
                ("code/more.luau", "return 1")]);
        Assert.Equal([
            "ok      well (0.1 s)",
            "FAILED  half (0.0 s)", "        ended before all of it was played",
            "ERROR no (in map > late, as it ends)", "FAILED  late (0.0 s)",
            "        ERROR no (in map > late, as it ends)", "7: 3 2 1",
        ], said);
    }

    // A message holds 255 letters, and is cut between them. What was asked before the map was
    // played anew answers nothing in it.
    [Fact]
    public void AnAnswerComesWhole()
    {
        const string Asks = """
            local long = ("a\u{e5}\u{100}\u{20ac}\u{1f600}"):rep(60) .. "\n1.1 0 \\"
            for i, text in { long .. "a", long .. "b", "" } do
              run(`{i}`, function()
                print(ask(Player(0), function() return text end) == text)
              end)
            end
            print(ask(Player(0), function() return "play 1" end))
            """;
        var said = Play("""
            mw.main()
            local file = "code/main.luau"
            mw.files[file] = mw.files[file]:gsub("play 1", "play 2")
            mw.main()
            for _, text in ipairs(sent) do
              if #text > 255 or not utf8.len(text) then said[1] = "cut badly" end
            end
            for _ = 1, 50 do clocks[1]() if #sent > 0 then answers() end end
            """, [("code/main.luau", Asks)]);
        Assert.Equal(["true", "true", "true", "play 2"], said);
    }

    private const string Armor = """
        local kept = { base = 0 }
        local armor: any = { name = "armor", base = 0, read = function() return kept.base end,
          write = function(_, value) kept.base = value end }

        """;

    // Something that the game turns on as well, by itself.
    private const string Safe = "local own, given = false :: any, false local safe: any = "
        + "{ name = 'safe', base = false, write = function(_, yes) given = yes end, read = "
        + "function() if own == nil then error('is it on?') end return own or given end } ";

    // Each piece as main.luau, and what it says.
    [Theory]
    // what a function makes that the game calls belongs to the script that is running
    [InlineData("run('a', function() ForGroup(nil, function() give(1, armor, 5) end) print(kept.base) wait(0.1) end) wait(0.2) print(kept.base)", "5|0")]
    [InlineData("run('a', function() ForGroup(nil, function() atEnd(function() print('end') end) end) wait(0.1) print('last') end) wait(0.2)", "last|end")]
    // a list may change while its members run
    [InlineData("local l = { 'a', 'b', 'c' } each(function() return l end):run('e', function(m) print(m) if m == 'a' then table.remove(l, 1) end end) wait(0.5)", "a|b|c")]
    [InlineData("local l = { 'a', 'b' } each(function() return l end):run('e', function(m) atEnd(function() print('-' .. m) table.remove(l) end) end) wait(0.1) table.remove(l, 1) wait(0.5) print('done')", "-a|-b|done")]
    // a wrong value is refused, and leaves the number as it was
    [InlineData("local no: any = nil print(pcall(function() give(1, armor, no) end)) give(1, armor, 2) print(kept.base)", "false code/main.luau:4: armor takes a number, not nil|2")]
    [InlineData("local change = give(1, armor, 1) print(pcall(function() change('x' :: any) end)) print(get(1, armor))", "false code/main.luau:4: armor takes a number, not x|1")]
    [InlineData("local stiff: any = { name = 'stiff', base = 0, write = function(_, v) if v == 5 then error('no 5') end kept.base = v end } run('a', function() give(1, stiff, 5) end) give(1, stiff, 3) print(kept.base)", "ERROR code/main.luau:4: no 5 (in map > main > a)|3")]
    // who listens anew while an event is told hears the next one
    [InlineData("local e = event('e') e():on(function() end) run('a', function() print(e('x'):wait()) print(e():wait()) end) happen(e, 1, 'x') happen(e, 2, 'x')", "1|2")]
    [InlineData("local fell: any = nil local died = event('died', nil, nil, function() return fell end) run('a', function() died('he', 'by'):wait() print('by') end) run('b', function() died('he'):wait() print('any') end) fell = 1 refresh('he')", "any")]
    // a number may change while it is written
    [InlineData("local once = true armor.write = function(o, v) kept.base = v if once then once = false detach('more', function() give(o, armor, 100) wait(9) end) end end give(1, armor, 5) print(kept.base, get(1, armor))", "105 105")]
    [InlineData("local n, change = 0, nil :: any armor.write = function(_, v) kept.base = v n += 1 if change and n < 40 then change(5) end end change = give(1, armor, 1) n = 0 change(5) print(n, kept.base)", "1 5")]
    // small changes by the game add up
    [InlineData("give(1, armor, 1) for _ = 1, 10 do kept.base += 0.04 run('a', function() give(1, armor, 2) end) end print(('%.2f'):format(kept.base))", "1.40")]
    // nor does one that shows something else than what was written
    [InlineData("local shows = 10 local hurt: any = nil hurt = { name = 'hurt', base = 0, read = function() return shows end, write = function(o, v) kept.base = v if v == 15 then give(o, hurt, 1) end end } give(1, hurt, 5) print(kept.base, get(1, hurt))", "16 16")]
    // what the game changes counts under what is multiplied, at once for get
    [InlineData("kept.base = 10 run('a', function() multiply(1, armor, 2) kept.base += 5 print(get(1, armor)) wait(0.2) print(kept.base, get(1, armor)) end) wait(0.3) print(kept.base)", "30|30 30|15")]
    [InlineData("run('a', function() multiply(1, armor, 2) end) print(kept.base)", "0")]
    // a switch that the game has on too goes off with neither, and is not on for good
    [InlineData(Safe + "own = true run('a', function() give(1, safe, true) own = false wait(0.2) print(given) end) wait(0.3) print(given)", "true|false")]
    [InlineData(Safe + "run('a', function() give(1, safe, true) own = true wait(0.2) end) wait(0.3) print(given, own)", "false true")]
    [InlineData(Safe + "run('a', function() give(1, safe, false) own = true wait(0.2) end) wait(0.3) print(given, own)", "false true")]
    [InlineData(Safe + "give(1, safe, true) own = nil wait(0.5) own = false print('told once')", "ERROR code/main.luau:4: is it on? (in safe)|told once")]
    // one that counts, as pauses do, is on once more after refresh, and stays off if it was
    [InlineData("local depth = 0 local halt: any = { name = 'halt', base = false, write = function(_, yes) depth += if yes then 1 else -1 end } local change = give(1, halt, false) refresh(1) print(depth) change(true) refresh(1) print(depth) change(false) print(depth)", "0|1|0")]
    // what one computer would do alone
    [InlineData("local change = give(1, armor, 1) only(Player(0), function() change(2) end)", "ERROR code/main.luau:4: armor: only one computer would change it (in on one computer)")]
    [InlineData("local all = each(function() return { 1 } end) only(Player(0), function() all:run('e', print) end)", "ERROR code/main.luau:4: e: only one computer would run it (in on one computer)")]
    [InlineData("only(Player(0), function() IssueImmediateOrder(nil, 'stop') end)", "ERROR code/main.luau:4: IssueImmediateOrder changes the game, and here only one computer would do it (in on one computer)")]
    [InlineData("only(Player(0), function() GetUnitLoc(nil) end)", "ERROR code/main.luau:4: GetUnitLoc changes the game, and here only one computer would do it (in on one computer)")]
    [InlineData("only(Player(0), function() print(BlzUnitIsAlive(nil), FirstOfGroup(nil) ~= nil) end)", "false true")]
    [InlineData("print(pcall(BlzGetHUDScale))", "false code/main.luau:4: BlzGetHUDScale differs from computer to computer: use it in only() or ask()")]
    // a race with nobody, and one who has ended himself
    [InlineData("print(race(function() error('no', 0) end, nil :: any))", "ERROR no (in map > main > race 1)|0")]
    [InlineData("local done = event('done', nil, nil, function() return 1 end) run('a', function() done(1):ends() print('goes on') end) run('b', function() run('c', function() end) end) print('end')", "end")]
    // what is wrong names the line of the map
    [InlineData("event('e', EVENT_PLAYER_UNIT_DEATH)", "ERROR code/main.luau:4: e: a function must give what happened (in map > main)")]
    [InlineData("for _ in pairs(nil :: any) do end", "ERROR code/main.luau:4: a loop needs a table, not nil (in map > main)")]
    [InlineData("for _ in { [{}] = 1 } :: any do end", "ERROR code/main.luau:4: a loop over keys of the type table has no fixed order: keep a list beside it (in map > main)")]
    [InlineData("each(function() return nil :: any end):run('e', print)", "ERROR its list is nil (in map > main > e)")]
    [InlineData("wait(nil :: any)", "ERROR code/main.luau:4: wait: number expected, got nil (in map > main)")]
    [InlineData("run('a' :: any)", "ERROR code/main.luau:4: run: function expected, got nil (in map > main)")]
    [InlineData("happen(nil :: any, 1)", "ERROR code/main.luau:4: happen: function expected, got nil (in map > main)")]
    [InlineData("stop(nil :: any)", "ERROR code/main.luau:4: stop: table expected, got nil (in map > main)")]
    // a loop reads the table itself
    [InlineData("for k, v in setmetatable({}, { __iter = function(_) return pairs({ 7 }) end }) :: any do print(k, v) end", "1 7")]
    [InlineData("local t = setmetatable({ a = 1, b = 2 }, { __index = function(_, k) error('no ' .. tostring(k)) end }) for k, v in t do print(k, v) end", "a 1|b 2")]
    public void Plays(string main, string said) => Assert.Equal(said,
        string.Join('|', Play(1, ("code/main.luau", Armor + main))).Replace('\t', ' '));
}
