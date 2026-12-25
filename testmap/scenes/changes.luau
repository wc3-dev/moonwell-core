-- Numbers that scripts give and multiply.
local plain, types = require "plain", require "types"

local function close(a: number, b: number, by: number?): boolean
  return math.abs(a - b) <= (by or 0.05)
end


scene("give and multiply add up, and go back in any order", function()
  local log: {string} = {}
  local pace: Stat<string, number> = {
    name = "pace", base = 100,
    write = function(_, value) table.insert(log, ("%.0f"):format(value)) end,
  }
  run("plus", function()
    give("he", pace, 50)
    wait(0.3)
  end)
  run("times", function()
    wait(0.1)
    multiply("he", pace, 0.8)
    wait(0.4)
  end)
  wait(0.2)
  check("both", get("he", pace) == 120, get("he", pace))
  check("and nothing for another", get("she", pace) == 100)
  wait(0.2)
  check("the times alone", get("he", pace) == 80, get("he", pace))
  wait(0.2)
  check("and as it was", get("he", pace) == 100, get("he", pace))
  local all = table.concat(log, " ")
  check("each change was written once", all == "150 120 80 100", all)
end)

scene("what is given can change meanwhile", function()
  local u = plain.unit("hfoo", Player(0), 0, 0)
  local was = BlzGetUnitArmor(u)
  local more = give(u, plain.armor, 5)
  local times = multiply(u, plain.armor, 2)
  check("at first", close(BlzGetUnitArmor(u), (was + 5) * 2), BlzGetUnitArmor(u))
  more(1)
  times(3)
  check("later", close(BlzGetUnitArmor(u), (was + 1) * 3), BlzGetUnitArmor(u))
end)

scene("on while any script gives it", function()
  local lit: Stat<string, boolean> = { name = "lit", base = false }
  for i = 1, 2 do
    run("lights it", function()
      give("lamp", lit, true)
      wait(0.2 * i)
    end)
  end
  wait(0.3)
  check("one is left", get("lamp", lit))
  wait(0.2)
  check("none is", not get("lamp", lit))
end)

scene("what the game changes meanwhile stays", function()
  local a, b = plain.unit("Hpal", Player(0), 0, 0), plain.unit("Hpal", Player(0), 0, 300)
  run("a while", function()
    give(a, plain.armor, 5)
    wait(0.1)
    for _, hero in ipairs { a, b } do SetHeroLevel(hero, 8, false) end
    wait(0.1)
    local has, due = get(a, plain.armor), BlzGetUnitArmor(b) + 5
    check("the levels count", close(has, due), `{has}, not {due}`)
    wait(0.1)
  end)
  wait(0.4)
  check("and are left", close(BlzGetUnitArmor(a), BlzGetUnitArmor(b)), BlzGetUnitArmor(a))
end)

scene("what the game changes counts under what is multiplied", function()
  local a, b = plain.unit("Hpal", Player(0), 0, 0), plain.unit("Hpal", Player(0), 0, 300)
  run("a while", function()
    multiply(a, plain.armor, 2)
    wait(0.1)
    for _, hero in ipairs { a, b } do SetHeroLevel(hero, 8, false) end
    wait(0.12)
    local has, due = BlzGetUnitArmor(a), 2 * BlzGetUnitArmor(b)
    check("the levels too", close(has, due), `{has}, not {due}`)
  end)
  wait(0.4)
  check("and are left", close(BlzGetUnitArmor(a), BlzGetUnitArmor(b)), BlzGetUnitArmor(a))
end)

scene("what the game has on too goes off with neither, and not later either", function()
  local safe: Stat<unit, boolean> = {
    name = "safe", base = false, read = BlzIsUnitInvulnerable, write = SetUnitInvulnerable,
  }
  local hero = plain.unit("Hpal", Player(0), 0, 0)
  UnitAddAbility(hero, FourCC(types.shield.id))
  wait(0.1)
  check("he takes the order", IssueImmediateOrder(hero, "divineshield"))
  wait(0.5)
  check("the game's own shield is on", BlzIsUnitInvulnerable(hero))
  local s = run("a while", function()
    give(hero, safe, true)
    wait(99)
  end)
  wait(1.5) -- it lasts a second
  check("he is safe without it", BlzIsUnitInvulnerable(hero))
  stop(s)
  check("until that ends too", not BlzIsUnitInvulnerable(hero))
end)

scene("what is given in a group's function goes with the script", function()
  local u, group = plain.unit("hfoo", Player(0), 0, 0), own(CreateGroup(), DestroyGroup)
  local was = BlzGetUnitArmor(u)
  GroupAddUnit(group, u)
  run("a while", function()
    ForGroup(group, function() give(GetEnumUnit(), plain.armor, 5) end)
    check("he has it", close(BlzGetUnitArmor(u), was + 5), BlzGetUnitArmor(u))
    wait(0.1)
  end)
  wait(0.2)
  check("and it is gone", close(BlzGetUnitArmor(u), was), BlzGetUnitArmor(u))
end)

scene("a wrong value is refused and spoils nothing", function()
  local u, nothing = plain.unit("Hpal", Player(0), 0, 0), nil :: any
  local was = BlzGetUnitArmor(u)
  local ok, why = pcall(function() give(u, plain.armor, nothing) end)
  local told = tostring(why):find("^scenes/changes.luau:%d+: armor takes a number, not nil")
  check("with its line", not ok and told ~= nil, why)
  -- the game takes no fraction here: that one fails as it is written
  local life: Stat<unit, number> = {
    name = "whole life", base = 0, read = BlzGetUnitMaxHP, write = BlzSetUnitMaxHP,
  }
  local most = BlzGetUnitMaxHP(u)
  run("fails", function() give(u, life, 0.5) end)
  check("that is told", #errors() > 0)
  give(u, plain.armor, 2)
  give(u, life, 10)
  check("the next ones count", close(BlzGetUnitArmor(u), was + 2), BlzGetUnitArmor(u))
  check("both", BlzGetUnitMaxHP(u) == most + 10, BlzGetUnitMaxHP(u))
end)

scene("a value that can't be written is not kept, and the next script's counts", function()
  local charges: Stat<string, number> = {
    name = "charges", base = 3,
    write = function(_, n) if n < 0 then error("no charges below 0", 0) end end,
  }
  local change = give("wand", charges, 0)
  local ok, why = pcall(change, -10)
  check("it is refused", not ok and why == "no charges below 0", why)
  check("also at first", not pcall(function() give("wand", charges, -10) end))
  run("a scroll", function()
    give("wand", charges, 1)
    check("the scroll works", get("wand", charges) == 4, get("wand", charges))
    wait(0.1)
  end)
  wait(0.2)
  check("and then it is as it was", get("wand", charges) == 3, get("wand", charges))
  check("nobody else is told of it", #errors() == 0)
end)

scene("refresh writes again what the game has dropped", function()
  local kept: {[string]: number}, depth = { he = 10 }, 0
  local read: Stat<string, number> = {
    name = "kept", base = 0, read = function(o) return kept[o] end,
    write = function(o, value) kept[o] = value end,
  }
  local counted: Stat<string, boolean> = { -- as the game counts pauses
    name = "counted", base = false, write = function(_, yes) depth += if yes then 1 else -1 end,
  }
  local s = run("gives", function()
    give("he", read, 5)
    give("he", counted, true)
    wait(99)
  end)
  kept.he = 20 -- he is another now, with 5 more of his own
  refresh("he")
  check("what is given is still on top", get("he", read) == 20 and kept.he == 20, kept.he)
  check("and one that counts is on, once more", depth == 1, depth)
  stop(s)
  check("and then nothing is left", kept.he == 15 and depth == 0, kept.he)
end)

scene("a number of the game's that is written twice is refused, one of the map's is not", function()
  local function pace(): Stat<unit, number>
    return { name = "pace", base = 1, write = function(u, value) SetUnitTimeScale(u, value) end }
  end
  local u, one, two = plain.unit("hfoo", Player(0), 0, 0), pace(), pace()
  local luck: Stat<unit, number>, other: Stat<unit, number> =
    { name = "luck", base = 0 }, { name = "luck", base = 0 }
  give(u, one, 2)
  multiply(u, one, 3)
  give(u, luck, 5)
  give(u, other, 1)
  check("two of the map's own are two", get(u, luck) == 5 and get(u, other) == 1, get(u, other))
  local ok, why = pcall(function() give(u, two, 2) end)
  local told = tostring(why):find("^scenes/changes.luau:%d+: two numbers are called pace")
  check("the second of the game's is refused", not ok and told ~= nil, why)
  check("and the first is as it was", get(u, one) == 9, get(u, one))
end)

scene("numbers of the map's own", function()
  local income: Stat<player, number> = { name = "income", base = 5 }
  local lucky: Stat<unit, boolean> = { name = "lucky", base = false }
  local mana: Stat<unit, number> = {
    name = "mana", base = 0,
    read = function(u) return BlzGetUnitMaxMana(u) end,
    write = function(u, value) BlzSetUnitMaxMana(u, math.floor(value)) end,
  }
  local u = plain.unit("Hpal", Player(0), 0, 0)
  local was = BlzGetUnitMaxMana(u)
  run("a while", function()
    give(Player(0), income, 10)
    multiply(Player(0), income, 2)
    give(u, lucky, true)
    give(u, mana, 100)
    wait(0.1)
  end)
  check("a player's", get(Player(0), income) == 30, get(Player(0), income))
  check("and not another's", get(Player(1), income) == 5, get(Player(1), income))
  check("a unit's", get(u, lucky))
  check("one that the game keeps", BlzGetUnitMaxMana(u) == was + 100, BlzGetUnitMaxMana(u))
  wait(0.2)
  local back = get(Player(0), income) == 5 and not get(u, lucky)
  check("all are back", back and BlzGetUnitMaxMana(u) == was)
end)
