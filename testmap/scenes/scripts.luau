-- Scripts: how they begin, wait and end.
local plain, early, hears = require "plain", require "early", require "hears"

local function close(a: number, b: number): boolean return math.abs(a - b) < 0.011 end

-- Seconds by the game's own time of day, in which an hour takes 20 of them.
local function sun(): number return GetFloatGameState(GAME_STATE_TIME_OF_DAY) * 20 end

scene("a script ends when its body returns, and what it made goes", function()
  local u: unit, order = nil :: any, {} :: {string}
  local s = run("one", function()
    u = plain.unit("hfoo", Player(0), 0, 0)
    atEnd(function() table.insert(order, "first") end)
    atEnd(function() table.insert(order, "last") end)
    run("inner", function()
      atEnd(function() table.insert(order, "inner") end)
      wait(9)
    end)
    wait(0.1)
  end)
  check("it runs at once", plain.lives(u))
  wait(0.12)
  check("the unit is gone", not plain.lives(u) and s.over)
  local all = table.concat(order, " ")
  check("the newest goes first", all == "inner last first", all)
end)

scene("stop ends a script at once, and what is stopped twice stays so", function()
  local ended = 0
  local s = run("endless", function()
    atEnd(function() ended += 1 end)
    while true do wait(0.02) end
  end)
  stop(s)
  stop(s)
  check("it ended once", s.over and ended == 1, ended)
end)

scene("detach outlives the script that started it", function()
  local ticks = 0
  run("short", function()
    detach("long", function()
      for _ = 1, 5 do
        wait(0.02)
        ticks += 1
      end
    end)
  end)
  wait(0.2)
  check("it went on", ticks == 5, ticks)
end)

scene("wait and now keep the game's time", function()
  local from = now()
  wait(1)
  check("a second is a second", close(now() - from, 1), now() - from)
  from = now()
  for _ = 1, 10 do wait(0) end
  check("the shortest wait is a step of the clock", close(now() - from, 0.2), now() - from)
  local before = sun()
  wait(2)
  check("as the sun has it", math.abs(sun() - before - 2) < 0.05, sun() - before)
end)

scene("a wait for ever ends with its script", function()
  local ended = false
  local s = run("keeps", function()
    atEnd(function() ended = true end)
    wait(math.huge)
  end)
  wait(1)
  check("it goes on", not s.over and not ended)
  stop(s)
  check("until it is stopped", s.over and ended)
end)

scene("waitUntil gives what it waited for", function()
  local value: string? = nil
  run("later", function()
    wait(0.3)
    value = "here"
    wait(1)
  end)
  local from = now()
  local got = waitUntil(function() return value end, 0.02)
  check("it has the value", got == "here", got)
  check("as soon as it was there", now() - from < 0.35, now() - from)
end)

scene("race: the first to return wins, and the others end", function()
  local gone = ""
  local first = race(function()
    atEnd(function() gone ..= "a" end)
    wait(5)
  end, function()
    atEnd(function() gone ..= "b" end)
    wait(0.1)
  end, function()
    atEnd(function() gone ..= "c" end)
    wait(5)
  end)
  check("the second wins", first == 2, first)
  check("all have ended", #gone == 3, gone)
  check("one that returns at once wins at once", race(function() end, function() wait(1) end) == 1)
end)

scene("race gives 0 when an error ended all", function()
  local first = race(function() error("one") end, function()
    wait(0.1)
    error("two")
  end)
  check("nobody won", first == 0, first)
  check("both are told", #errors() == 2)
end)

scene("each: a script for every member, for as long as it is one", function()
  local list, log = { "a", "b" }, {} :: {string}
  local all = each(function() return list end, 0.02):run("member", function(m)
    table.insert(log, "+" .. m)
    atEnd(function() table.insert(log, "-" .. m) end)
  end)
  wait(0.05)
  list = { "b", "c", "b" }
  wait(0.05)
  list = {}
  wait(0.05)
  list = { "a" }
  wait(0.05)
  stop(all)
  local said = table.concat(log, " ")
  check("they come and go", said == "+a +b -a +c -b -c +a -a", said)
end)

scene("each: its list may change while its members run", function()
  local list, log = { "a", "b", "c" }, {} :: {string}
  each(function() return list end, 0.02):run("member", function(m)
    table.insert(log, "+" .. m)
    atEnd(function()
      table.insert(log, "-" .. m)
      if m == "b" then table.remove(list) end -- and c goes too
    end)
    if m == "a" then table.remove(list, 1) end
  end)
  wait(0.1)
  table.remove(list, 1)
  wait(0.1)
  local said = table.concat(log, " ")
  check("each comes and goes", said == "+a +b +c -a -b -c", said)
end)

scene("during: again each time that it holds again", function()
  local holds, count, on = false, 0, false
  during(function() return holds end, 0.02):run("while it holds", function()
    count += 1
    on = true
    atEnd(function() on = false end)
  end)
  wait(0.05)
  check("not yet", count == 0)
  holds = true
  wait(0.1)
  check("once", count == 1 and on)
  holds = false
  wait(0.05)
  check("and off", not on)
  holds = true
  wait(0.05)
  check("and again", count == 2 and on, count)
end)

scene("own keeps anything that the game can make", function()
  local thing: item, bolt: lightning = nil :: any, nil :: any
  run("a while", function()
    thing = own(CreateItem(FourCC("ratc"), 0, 0), RemoveItem)
    bolt = own(AddLightning("CLPB", true, 0, 0, 300, 0), DestroyLightning)
    wait(0.1)
  end)
  check("it is there", GetItemTypeId(thing) ~= 0)
  wait(0.2)
  check("and gone", GetItemTypeId(thing) == 0)
end)

scene("an error ends its script and what it made, and nothing else", function()
  local u: unit = nil :: any
  local after = false
  run("wrong", function()
    u = plain.unit("hfoo", Player(0), 0, 0)
    wait(0.1)
    local nothing: any = nil
    print(nothing.x)
  end)
  run("right", function()
    wait(0.2)
    after = true
  end)
  wait(0.3)
  local told = errors()
  check("the unit is gone", not plain.lives(u))
  check("the other went on", after)
  check("the error names its line and script", #told == 1
    and told[1]:find("^scenes/scripts.luau:%d+: .*in map > .* > wrong%)$") ~= nil, told[1])
end)

scene("a loop that never waits is stopped", function()
  run("stuck", function()
    local n = 0
    while true do n += 1 end
  end)
  local told = errors()
  check("with an error", #told == 1 and told[1]:find("a loop that never waits") ~= nil, told[1])
  wait(0.1)
end)

scene("only a script can wait, and not as it ends", function()
  atEnd(function() end)
  local s = run("ends", function() atEnd(function() wait(1) end) end)
  check("it has ended all the same", s.over)
  local told = errors()
  check("with an error", #told == 1 and told[1]:find("can't wait as it ends") ~= nil, told[1])
end)

scene("a thousand scripts wake at each step", function()
  local count = 0
  for _ = 1, 1000 do
    run("one of many", function()
      while true do
        wait(0.02)
        count += 1
      end
    end)
  end
  local before = sun()
  wait(1)
  check("each did all its turns", math.abs(count - 50000) <= 1000, count)
  check("in time", math.abs(sun() - before - 1) < 0.05, sun() - before)
end)

scene("what is made as a script ends goes at once", function()
  local u, notes = plain.unit("hfoo", Player(0), 0, 0), 0
  local was, inside = get(u, plain.armor), 0
  run("short", function()
    atEnd(function()
      give(u, plain.armor, 5)
      inside = get(u, plain.armor)
      run("too late", function() notes += 1 end)
      detach("lasts", function()
        give(u, plain.armor, 2)
        wait(0.2)
      end)
    end)
  end)
  local stays = get(u, plain.armor) - was
  check("nothing stays but what is detached", stays == 2, stays)
  check("it did not outlive the call", inside == was, inside - was)
  check("a script that starts then does not run", notes == 0)
  wait(0.3)
  check("and that ends too", get(u, plain.armor) == was)
end)

scene("nothing in a script goes on once that is over", function()
  local done, went = event("done") :: Event<boolean>, 0
  local s = run("one", function()
    run("waits", function()
      done():wait()
      went += 1
    end)
    atEnd(function() happen(done, true) end) -- the newest, so it is taken back first
    wait(9)
  end)
  stop(s)
  check("also not as it is taken back", went == 0, went)
end)

scene("race with one function waits for it", function()
  local from = now()
  local one = race(function() wait(0.3) end)
  check("until it returns", one == 1 and math.abs(now() - from - 0.3) < 0.03, now() - from)
end)

scene("own says when the game has made nothing", function()
  local ok, why = pcall(function() own(CreateItem(0, 0, 0), RemoveItem) end)
  local told = tostring(why):find("^scenes/scripts.luau:%d+: there is nothing")
  check("with the line", not ok and told ~= nil, why)
end)

scene("what a file starts as it is loaded begins when all are there", function()
  check("not before", early.first == "all files are loaded", early.first)
  check("at the very start, before anything else plays", early.at == 0, early.at)
  check("only a script can end with something, not a file", early.refused)
  local s = run("one", function() early.ran = true end)
  check("and from then on at once", early.ran and s.over)
  check("a later file hears of what an earlier one did", hears.deaths == 1, hears.deaths)
end)
