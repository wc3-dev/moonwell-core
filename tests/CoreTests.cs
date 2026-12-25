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
        function TriggerAddCondition(t, act) if t.hears then answers = act else dies = act end end
        function KillUnit(who) local before = dying dying = who dies() dying = before end
        function GetTriggerUnit() return dying end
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
            scene("outer", function() scene("inner", function() end) end)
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
            "        ERROR no (in map > late, as it ends)",
            "ERROR scenes/tools.luau:5: a scene can't be in another (in map > outer)",
            "FAILED  outer (0.0 s)", "        ended before all of it was played",
            "        ERROR scenes/tools.luau:5: a scene can't be in another (in map > outer)",
            "7: 4 3 1",
        ], said);
    }

    // What files roll as they are loaded is the same each time too.
    [Fact]
    public void AFileRollsTheSameInEachRunOfAScene()
    {
        var said = Play("""
            local rolled = 1
            function SetRandomSeed(seed) rolled = seed end
            function GetRandomInt() rolled = rolled * 16807 % 2147483647 return rolled end
            function mw.answer() end
            mw.again = mw.fresh
            os.clock = function() return 0 end
            for _ = 1, 2 do
              mw.scenes(7, "cards")
              for _ = 1, 100 do mw.step() if clocks[1] then clocks[1]() end end
              GetRandomInt()
            end
            """, [("code/main.luau", ""), ("code/deck.luau", "return GetRandomInt(1, 100)"),
            ("scenes/cards.luau", "scene('cards', function() print(require 'deck') end)")]);
        Assert.Equal(4, said.Length);
        Assert.Equal(said[0], said[2]);
    }

    // Who waits for what has happened is told in the order in which files make the events.
    [Fact]
    public void WhatHasHappenedIsToldInTheOrderOfTheEvents() => Assert.Equal(["a", "b"], Play(1,
        ("code/tells.luau", """
            local tells = { gone = {} :: {[string]: number} }
            local function past(x) return tells.gone[x] end
            tells.a, tells.b = event("a", nil, nil, past), event("b", nil, nil, past)
            return tells
            """),
        ("code/main.luau", """
            local tells = require "tells"
            for _, name in { "b", "a" } do
              run(name, function() tells[name]("x"):wait() print(name) end)
            end
            tells.gone.x = 5
            refresh("x")
            """)));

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

    // `mw twin` answers as the core does.
    [Fact]
    public void ATwinIsAskedAsAnyPlayer()
    {
        const string Asks = "print(ask(Player(0), function() return nil :: any end) == '')";
        var said = Play("""
            load(mw.files["tool/twin.luau"], "=tool/twin.luau")(mw)
            mw.again, mw.play, mw.beat = mw.fresh, mw.main, 0
            function mw.answer() end
            function GetPlayerController() return MAP_CONTROL_USER end
            mw.twin(1, "", 1, nil)
            for _ = 1, 62 do mw.beat = mw.beat + 1 mw.step() end
            for _ = 1, 20 do clocks[1]() end
            """, [("code/main.luau", Asks)]);
        Assert.Contains("true", said);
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
    // what is refused later is not kept either, and the next script's number counts
    [InlineData("local charges: any = { name = 'charges', base = 3, write = function(_, n) if n < 0 then error('no charges below 0', 0) end print('has', n) end } local change = give(1, charges, 0) print(pcall(change, -10)) run('a scroll', function() give(1, charges, 1) print('works') end) print(get(1, charges))", "false no charges below 0|has 4|works|has 3|3")]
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
    // one that can't be looked at for a while is told once, and looked at again
    [InlineData(Safe + "give(1, safe, true) own = nil wait(0.5) own, given = false, false wait(0.2) print(given)", "ERROR code/main.luau:4: is it on? (in safe)|true")]
    // also when it could not be written as the last script that gave it ended
    [InlineData(Safe + "run('a', function() give(1, safe, true) own = nil end) own = false wait(0.3) run('b', function() give(1, safe, true) given = false wait(0.2) print(given) end)", "ERROR code/main.luau:4: is it on? (in map > main > a, as it ends)|true")]
    // what the game sets anew, as the speed of a unit that turns into another type, is no loss of
    // the thing's own if `read` gives that alone
    [InlineData("local own, has = 270, 0 local speed: any = { name = 'speed', base = 0, read = function() return own end, write = function(_, v) has = v end } run('a', function() give(1, speed, 50) print(has) own, has = 300, 300 refresh(1) print(has) end) print(has)", "320|350|300")]
    [InlineData("udg_Score = 7 udg_Score += 1 print(udg_Score)", "8")]
    [InlineData("score = 7", "ERROR code/main.luau:4: score is not known here: write local score (in map > main)")]
    // what one computer would do alone
    [InlineData("local change = give(1, armor, 1) only(Player(0), function() change(2) end)", "ERROR code/main.luau:4: armor: only one computer would change it (in on one computer)")]
    [InlineData("local all = each(function() return { 1 } end) only(Player(0), function() all:run('e', print) end)", "ERROR code/main.luau:4: e: only one computer would run it (in on one computer)")]
    [InlineData("only(Player(0), function() IssueImmediateOrder(nil, 'stop') end)", "ERROR code/main.luau:4: IssueImmediateOrder changes the game, and here only one computer would do it (in on one computer)")]
    [InlineData("only(Player(0), function() GetUnitLoc(nil) end)", "ERROR code/main.luau:4: GetUnitLoc changes the game, and here only one computer would do it (in on one computer)")]
    [InlineData("only(Player(0), function() print(BlzUnitIsAlive(nil), FirstOfGroup(nil) ~= nil) end)", "false true")]
    [InlineData("only(Player(0), function() MultiboardDisplay(nil, true) TimerDialogDisplay(nil, true) EnableUserControl(false) UnitAddIndicator(nil, 255, 0, 0, 255) print('shown') end)", "shown")]
    [InlineData("print(pcall(BlzFrameIsVisible))", "false code/main.luau:4: BlzFrameIsVisible differs from computer to computer: use it in only() or ask()")]
    [InlineData("print(pcall(GetAllyColorFilterState))", "false code/main.luau:4: GetAllyColorFilterState differs from computer to computer: use it in only() or ask()")]
    [InlineData("print(pcall(IsMultiboardDisplayed))", "false code/main.luau:4: IsMultiboardDisplayed differs from computer to computer: use it in only() or ask()")]
    // nor does what one computer counts alone stop a loop there that the others go on with
    [InlineData("only(Player(0), function() for _ = 1, 5900000 do end end) for _ = 1, 200000 do end print('end')", "end")]
    [InlineData("print(pcall(BlzGetHUDScale))", "false code/main.luau:4: BlzGetHUDScale differs from computer to computer: use it in only() or ask()")]
    [InlineData("local gone = event('gone', nil, nil, function(x) return x end) run('s', function() only(Player(0), function() gone('he'):ends() end) end) wait(0.1)", "ERROR code/main.luau:4: gone: only one computer would end it (in on one computer)")]
    [InlineData("local gone = event('gone', nil, nil, function(x) return x end) run('s', function() only(Player(0), function() gone('he'):wait() end) end) wait(0.1)", "ERROR code/main.luau:4: only one computer would wait (in on one computer)")]
    [InlineData("only(Player(0), function() wait(1) end)", "ERROR code/main.luau:4: wait changes the game, and here only one computer would do it (in on one computer)")]
    // a race with nobody, and one who has ended himself
    [InlineData("print(race(function() error('no', 0) end, nil :: any))", "ERROR no (in map > main > race 1)|0")]
    [InlineData("local done = event('done', nil, nil, function() return 1 end) run('a', function() done(1):ends() print('goes on') end) run('b', function() run('c', function() end) end) print('end')", "end")]
    [InlineData("local me: any = nil me = run('a', function() wait(0.1) stop(me) print('goes on') end) wait(0.2) print('end')", "end")]
    [InlineData("local all: any = nil all = run('a', function() run('b', function() wait(0.1) stop(all) print('goes on') end) wait(9) end) wait(0.2) print(all.over)", "true")]
    [InlineData("run('a', function() local me: any = nil me = run('b', function() wait(0.1) print(('x'):gsub('x', function() stop(me) return 'y' end)) wait(0.1) print('goes on') end) wait(9) end) wait(0.5)", "y 1")]
    // one that ends as another is taken back is no reason to stop halfway
    [InlineData("local x = event('x') local s = run('curse', function() atEnd(function() print('taken back') end) atEnd(function() x('y'):ends() end) wait(9) end) run('priest', function() stop(s) print('goes on') end) wait(0.1)", "taken back|goes on")]
    // each hears of a death that another one brings, however many there are
    [InlineData("local died, n = event('died', EVENT_PLAYER_UNIT_DEATH, function() return GetTriggerUnit(), GetTriggerUnit() end), 0 died():on(function(who) n += 1 if who < 300 then KillUnit(who + 1) end end) KillUnit(1) wait(0.5) print(n)", "300")]
    // what has happened may be a false
    [InlineData("local on = event('on', nil, nil, function() return false end) run('a', function() print(on('x'):wait()) end) wait(0.1) print('end')", "false|end")]
    [InlineData("local on = event('on', nil, nil, function() return false end) run('a', function() on('x'):ends() print('goes on') end) print('end')", "end")]
    [InlineData("local is: any = nil local on = event('on', nil, nil, function() return is end) run('a', function() print(on('x'):wait()) end) refresh('x') is = false refresh('x')", "false")]
    // one for a unit that isn't there would hear of all
    [InlineData("local e = event('e') print(pcall(function() e(nil) end))", "false code/main.luau:4: e: there is nothing to hear of: the game has not made it")]
    [InlineData("local e = event('e') e() e(nil, 'by') e('to') print('fine')", "fine")]
    // one that a script makes hears the game while somebody listens, also after that script
    [InlineData("run('a', function() local e = event('e', function() atEnd(function() print('gone') end) end, function() return 1 end) race(function() e():wait() end, function() wait(0.1) end) print('over') end) wait(0.3)", "over|gone")]
    [InlineData("local e: any = nil run('a', function() e = event('e', function() print('begins') atEnd(function() print('gone') end) end, function() return 1 end) end) for _ = 1, 2 do run('b', function() e():on(print) wait(0.15) end) wait(0.3) end", "begins|gone|begins|gone")]
    [InlineData("local gone: any = {} run('a', function() local e = event('e', nil, nil, function(x) return gone[x] end) run('b', function() print(e('x'):wait()) end) wait(0.2) gone.x = 5 refresh('x') wait(0.1) end) wait(0.5)", "5")]
    // what is wrong names the line of the map
    [InlineData("run('a', function() return wait('1' :: any) end)", "ERROR code/main.luau:4: wait: number expected, got string (in map > main > a)")]
    [InlineData("local all: any = {} all[GetPlayerId(Player(5))].kills += 1", "ERROR code/main.luau:4: attempt to index a nil value (in map > main)")]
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
    [InlineData("local n = 3 for i in setmetatable({}, { __call = function() n -= 1 return if n >= 0 then n else nil end }) :: any do print(i) end", "2|1|0")]
    [InlineData("local pairs = { 7, 8 } for _, v in pairs do print(v) end", "7|8")]
    // an if as a value may have what a function takes
    [InlineData("local function f(...) local a = if select('#', ...) > 0 then (...) else nil print(a) end f(5) f()", "5|nil")]
    public void Plays(string main, string said) => Assert.Equal(said,
        string.Join('|', Play(1, ("code/main.luau", Armor + main))).Replace('\t', ' '));
}
