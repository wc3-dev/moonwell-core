-- Things that happen: the map's own and the game's.
local plain = require "plain"

scene("on lasts as long as its script, and each time has a script of its own", function()
  local solved = event("solved") :: Event<string>
  local log: {string} = {}
  local s = run("listens", function()
    solved():on(function(what)
      wait(0.1)
      table.insert(log, what)
    end)
    wait(0.35)
  end)
  happen(solved, "one")
  wait(0.05)
  happen(solved, "two")
  wait(0.25)
  happen(solved, "three") -- its script is cut off with the one that listens
  wait(0.2)
  happen(solved, "four")
  wait(0.2)
  check("two were heard to the end", table.concat(log, " ") == "one two", table.concat(log, " "))
  check("the listener is over", s.over)
end)

scene("an event of the map's own, told to one and by another", function()
  local traded = event("traded") :: Event<number>
  local all, mine, his, both = 0, 0, 0, 0
  traded():on(function(n) all += n end)
  traded(Player(0)):on(function(n) mine += n end)
  traded(nil, Player(1)):on(function(n) his += n end)
  traded(Player(0), Player(1)):on(function(n) both += n end)
  happen(traded, 1, Player(0), Player(1))
  happen(traded, 10, Player(1), Player(0))
  happen(traded, 100, Player(0), Player(2))
  happen(traded, 1000)
  check("anyone hears all", all == 1111, all)
  check("the one it is done to", mine == 101, mine)
  check("the one who does it", his == 1, his)
  check("or only both", both == 1, both)
end)

scene("the game's: on, wait and ends", function()
  local a, b = plain.unit("hfoo", Player(0), 0, 0), plain.unit("hfoo", Player(1), 200, 0)
  local heard: {string}, ended = {}, false
  plain.dies(a):on(function(d)
    table.insert(heard, if d.unit == a and d.killer == b then "a by b" else "?")
  end)
  plain.dies(nil, b):on(function() table.insert(heard, "by b") end)
  plain.dies():on(function() table.insert(heard, "any") end)
  plain.dies(b):on(function() table.insert(heard, "b") end)
  run("until he dies", function()
    atEnd(function() ended = true end)
    plain.dies(a):ends()
    wait(9)
  end)
  run("kills", function()
    wait(0.1)
    UnitDamageTarget(b, a, 9999, true, false, ATTACK_TYPE_HERO, DAMAGE_TYPE_NORMAL, nil)
  end)
  local d = plain.dies(a):wait()
  check("what happened is given", d.unit == a and d.killer == b)
  check("the script ended with him", ended)
  wait(0.02) -- a script that waits goes on at once, before those that are told after it
  table.sort(heard)
  local all = table.concat(heard, ", ")
  check("to him, by the other, and any", all == "a by b, any, by b", all)
end)

scene("the game's, of a kind that needs a trigger of its own", function()
  local spot = own(Rect(-300, -1900, 0, -1600), RemoveRect)
  local region = own(CreateRegion(), RemoveRegion)
  RegionAddRect(region, spot)
  local entered = event("entered", function(t) TriggerRegisterEnterRegion(t, region, nil) end,
    function() return GetTriggerUnit(), GetTriggerUnit() end)
  local u, came = plain.unit("hfoo", Player(0), -600, -1750), 0
  entered(u):on(function() came += 1 end)
  IssuePointOrder(u, "move", -150, -1750)
  local how = race(function() entered(u):wait() end, function() wait(4) end)
  check("he is seen to enter, once", how == 1 and came == 1, came)
end)

scene("the game's, of several kinds at once", function()
  local ordered = event("ordered", {
    EVENT_PLAYER_UNIT_ISSUED_ORDER, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER,
  }, function() return GetIssuedOrderId(), GetTriggerUnit() end)
  local u, orders = plain.unit("hfoo", Player(0), 0, 0), 0
  ordered(u):on(function() orders += 1 end)
  IssuePointOrder(u, "move", 300, 0)
  IssueImmediateOrder(u, "stop")
  check("both kinds of order are told", orders == 2, orders)
end)

scene("one that has happened already is not waited for", function()
  local built: {[string]: boolean}, log = {}, {} :: {string}
  local done = event("done", nil, nil, function(what: string): string?
    return if built[what] then what .. " stands" else nil
  end)
  done("camp"):on(function() table.insert(log, "on") end)
  run("waits", function() table.insert(log, done("camp"):wait()) end)
  run("ends with it", function()
    done("camp"):ends()
    atEnd(function() table.insert(log, "ended") end)
    wait(99)
  end)
  check("they wait", #log == 0, #log)
  built.camp = true
  refresh("camp") -- it was built without a word
  local all = table.concat(log, ", ")
  check("who waits hears it, and on does not", all == "camp stands, ended", all)
  check("who asks later has it at once", done("camp"):wait() == "camp stands")
  local late = run("late", function()
    done("camp"):ends()
    wait(99)
  end)
  check("and who would end with it ends", late.over)
end)

scene("refresh wakes nobody who waits for a certain killer", function()
  local fallen: {[string]: boolean}, woken = {}, {} :: {string}
  local falls = event("falls", nil, nil, function(who: string): boolean?
    return fallen[who]
  end)
  run("by her", function() falls("he", "she"):wait() table.insert(woken, "by her") end)
  run("by any", function() falls("he"):wait() table.insert(woken, "by any") end)
  fallen.he = true
  refresh("he")
  check("only who waits for any", table.concat(woken, ", ") == "by any", table.concat(woken, ", "))
end)

scene("a script that ends itself goes no further", function()
  local done, on = event("done", nil, nil, function() return true end), false
  run("ends", function()
    done("it"):ends()
    on = true
  end)
  check("not a line", not on)
end)

scene("a script that asks to end as it ends is taken back like any other", function()
  local falls, hero = event("falls"), plain.unit("Hpal", Player(0), 0, 0)
  local was, on = BlzGetUnitArmor(hero), false
  local curse = run("curse", function()
    give(hero, plain.armor, -5)
    atEnd(function() falls("x"):ends() end)
    wait(9)
  end)
  check("it is on him", BlzGetUnitArmor(hero) < was - 4, BlzGetUnitArmor(hero))
  run("priest", function()
    stop(curse)
    on = true
  end)
  check("who stops it goes on", on)
  check("and the armor is back", math.abs(BlzGetUnitArmor(hero) - was) < 0.05)
end)

scene("where one death brings the next, all are heard", function()
  local all: {unit}, bursts = {}, 0
  for i = 0, 59 do all[i + 1] = plain.unit("ugho", Player(1), i // 6 * 60, i % 6 * 60) end
  plain.dies():on(function(d)
    bursts += 1
    for _, u in ipairs(all) do
      local dx, dy = GetUnitX(u) - GetUnitX(d.unit), GetUnitY(u) - GetUnitY(d.unit)
      if plain.lives(u) and dx * dx + dy * dy < 100 * 100 then KillUnit(u) end
    end
  end)
  KillUnit(all[1])
  wait(1)
  check("all of them", bursts == 60, bursts)
end)

scene("five hundred things are listened to", function()
  local told, heard = event("told") :: Event<number>, 0
  for i = 1, 500 do told(i):on(function(n) heard += n end) end
  for i = 1, 500 do happen(told, 1, i) end
  check("each hears its own", heard == 500, heard)
end)
