local more = require "more"

-- Hurts a unit by a plain amount that armor takes its part of.
local function blow(by: unit, target: unit, amount: number): ()
  UnitDamageTarget(by, target, amount, true, false, ATTACK_TYPE_HERO, DAMAGE_TYPE_NORMAL, nil)
end

local function pair(): (unit, unit)
  local a, b = spawn("hfoo", Player(0), at(0, 0)), spawn("hfoo", Player(1), at(200, 0))
  give(a, paused, true)
  give(b, paused, true)
  return a, b
end

scene("died: on, wait and ends", function()
  local a, b = pair()
  local heard: {string}, ended = {}, false
  died(a):on(function(d) table.insert(heard, if d.unit == a and d.killer == b then "a by b" else "?") end)
  died(nil, b):on(function() table.insert(heard, "by b") end)
  died():on(function() table.insert(heard, "any") end)
  died(b):on(function() table.insert(heard, "b") end)
  run("until he dies", function()
    atEnd(function() ended = true end)
    died(a):ends()
    wait(9)
  end)
  run("kills", function()
    wait(0.1)
    blow(b, a, 9999)
  end)
  local d = died(a):wait()
  check("what happened is given", d.unit == a and d.killer == b)
  check("the script ended with him", ended)
  wait(0.02) -- a script that waits goes on at once, before those that are told after it
  table.sort(heard)
  local all = table.concat(heard, ", ")
  check("to him, by the other, and any", all == "a by b, any, by b", all)
end)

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

scene("an event of the game's that the core does not have", function()
  local spot, region = own(Rect(-300, -1900, 0, -1600), RemoveRect), own(CreateRegion(), RemoveRegion)
  RegionAddRect(region, spot)
  local entered = event("entered", function(t) TriggerRegisterEnterRegion(t, region, nil) end,
    function() return GetTriggerUnit(), GetTriggerUnit() end)
  local u, came = spawn("hfoo", Player(0), at(-600, -1750)), 0
  entered(u):on(function() came += 1 end)
  IssuePointOrder(u, "move", -150, -1750)
  local how = race(function() entered(u):wait() end, function() wait(4) end)
  check("he is seen to enter, once", how == 1 and came == 1, came)
end)

scene("an event of several kinds at once", function()
  local u, orders = spawn("hfoo", Player(0), at(0, 0)), 0
  more.ordered(u):on(function() orders += 1 end)
  IssuePointOrder(u, "move", 300, 0)
  IssueImmediateOrder(u, "stop")
  check("both kinds of order are told", orders == 2, orders)
end)

scene("a hit can be taken, changed and read as it lands", function()
  local a, b = pair()
  local full = GetWidgetLife(b)
  run("one shield", function()
    local w = wound(b):wait()
    w.amount = 0
  end)
  blow(a, b, 100)
  check("the first is taken", GetWidgetLife(b) == full, GetWidgetLife(b))
  local seen = 0
  hurt(b):on(function(w) seen = w.amount end)
  blow(a, b, 100)
  local lost = full - GetWidgetLife(b)
  check("the second is not", lost > 50, lost)
  check("hurt gives what came through", math.abs(seen - lost) < 0.1, seen)
end)

scene("two scripts change a hit, made in either order", function()
  local a, b = pair()
  local c = spawn("hfoo", Player(1), at(200, 200))
  give(c, paused, true)
  local function twice(h: Hit): () h.times *= 2 end
  local function thirty(h: Hit): () h.plus += 30 end
  hit(b):on(twice)
  hit(b):on(thirty)
  hit(c):on(thirty)
  hit(c):on(twice)
  blow(a, b, 40)
  blow(a, c, 40)
  local one, two = GetWidgetLife(b), GetWidgetLife(c)
  check("the order does not matter", math.abs(one - two) < 0.5, one - two)
end)

scene("four features that know nothing of each other meet in one hit", function()
  local seen: {[string]: boolean}, kinds = {}, 0
  more.everyHit = true
  atEnd(function() more.everyHit = false end)
  for n = 0, 23 do
    local a, b = spawn("Hpal", Player(0), at(n * 60 - 700, 1500)), spawn("hfoo", Player(1), at(n * 60 - 700, 1700))
    give(a, paused, true)
    give(b, paused, true)
    SetWidgetLife(a, 100)
    local left = function(): number return 0 end
    local make = {
      function() more.crit(a, 2) end,
      function() left = more.shield(b, 30) end,
      function()
        give(a, more.lifesteal, 0.5)
        more.leech(a)
      end,
      function() more.thorns(b, 10) end,
    }
    local rest, k = { 1, 2, 3, 4 }, n
    for i = 4, 1, -1 do -- each of the 24 orders once
      make[table.remove(rest, k % i + 1) or 1]()
      k = k // i
    end
    blow(a, b, 40)
    local how = ("target %.1f, attacker %.1f, shield %.1f"):format(GetWidgetLife(b), GetWidgetLife(a), left())
    if not seen[how] then kinds += 1 end
    seen[how] = true
  end
  check("24 orders, one result", kinds == 1, kinds)
end)

scene("a script that strikes another while a hit is worked out", function()
  local a, b = pair()
  local c, d = spawn("hfoo", Player(1), at(200, 200)), spawn("hfoo", Player(1), at(200, 400))
  hit(b):on(function(h)
    blow(a, d, 20)
    h.plus += 30
  end)
  hit(c):on(function(h) h.plus += 30 end)
  blow(a, b, 40)
  blow(a, c, 40)
  local full = BlzGetUnitMaxHP(b)
  check("both keep their own amount", math.abs(GetWidgetLife(b) - GetWidgetLife(c)) < 0.1)
  check("so does the one in the middle", full - GetWidgetLife(d) < 21, full - GetWidgetLife(d))
end)

scene("three hundred units are listened to", function()
  local by, heard = spawn("hfoo", Player(0), at(0, 1000)), 0
  local units: {unit} = {}
  for i = 1, 300 do
    units[i] = spawn("hfoo", Player(1), at(-1500 + i % 25 * 60, 900 + i // 25 * 40))
    hit(units[i]):on(function() heard += 1 end)
  end
  for _, u in units do blow(by, u, 0.1) end
  check("each hears its own", heard == 300, heard)
end)

scene("a unit that is dead or removed counts as one that has died", function()
  local log: {string} = {}
  local a, b, c = spawn("hfoo", Player(0), at(0, 0)), spawn("hfoo", Player(0), at(100, 0)),
    spawn("hfoo", Player(0), at(200, 0))
  died():on(function() table.insert(log, "on") end)
  run("ends with c", function()
    died(c):ends()
    atEnd(function() table.insert(log, "end") end)
    wait(99)
  end)
  run("waits for c", function()
    local d = died(c):wait()
    table.insert(log, "wait " .. tostring(d.unit == c and d.killer == nil))
    wait(99)
  end)
  RemoveUnit(c)
  local all = table.concat(log, ", ")
  check("removed: who waits goes on, who ends with it ends, on hears nothing", all == "end, wait true", all)
  KillUnit(b)
  KillUnit(a)
  for _, u in ipairs { a, b, c } do died(u):wait() end -- one after the other, all dead by now
  local late = run("late", function()
    died(b):ends()
    wait(99)
  end)
  check("who would end with a dead one ends", late.over)
end)
