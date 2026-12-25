local me, foe = Player(0), Player(1)
local loads = event("loads", function(t) TriggerRegisterGameEvent(t, EVENT_GAME_LOADED) end,
  function() return true end)
local died = event("died", EVENT_PLAYER_UNIT_DEATH, function()
  return GetKillingUnit() or true, GetTriggerUnit()
end)
local armor: Stat<unit, number> = {
  name = "armor", base = 0, read = BlzGetUnitArmor, write = BlzSetUnitArmor,
}

scene("a saved game goes on where it was", function()
  local hero = own(CreateUnit(me, FourCC("Hpal"), 0, 0, 270), RemoveUnit)
  local grunt = own(CreateUnit(foe, FourCC("ogru"), 600, 0, 270), RemoveUnit)
  PauseUnit(grunt, true)
  local plain = BlzGetUnitArmor(grunt)

  -- scripts that wait in every way
  local ticks, deep, raced, dead, chats = 0, 0, 0, false, 0
  local shared = 0 -- by a script that waits and a function in it, which a save would tear apart
  run("ticks", function()
    while true do
      wait(0.1)
      ticks += 1
    end
  end)
  run("deep", function()
    while true do
      pcall(function()
        local function inner() wait(0.1) end
        inner()
        deep += 1
      end)
    end
  end)
  run("races", function()
    while true do
      race(function() wait(0.3) end, function() wait(5) end)
      raced += 1
    end
  end)
  run("shares", function()
    local mine = 0
    local function add(): () mine += 1 end
    while true do
      wait(0.1)
      add()
      shared = mine
    end
  end)
  each(function(): {unit}
    return if GetWidgetLife(grunt) > 0 then { grunt } else {}
  end):run("aura", function(u) give(u, armor, 5) end)
  died(grunt):on(function() dead = true end)
  during(function() return dead end):run("mourns", function() chats += 1 end)
  local names: {[any]: string} = {}
  local tree = own(CreateDestructable(FourCC("LTlt"), 0, 600, 0, 1, 0), RemoveDestructable)
  names[hero], names[grunt], names[me], names[tree] = "hero", "grunt", "me", "tree"

  local loaded = false
  loads():on(function() loaded = true end)
  wait(1)
  local before = { ticks = ticks, deep = deep, raced = raced, shared = shared }
  check("all go on", ticks >= 8 and deep >= 8 and raced >= 3 and shared >= 8)
  SaveGameCheckpoint("mwtest", false)
  for _ = 1, 4 do
    wait(0.5)
    if loaded then break end
  end
  if not loaded then
    print("loading")
    LoadGame("mwtest.w3z", false)
    wait(10)
    check("the game loads", false)
    return
  end

  wait(1)
  check("a script goes on", ticks > before.ticks + 7, ticks - before.ticks)
  check("one that waits deep down", deep > before.deep + 7, deep - before.deep)
  check("one that races", raced > before.raced + 1, raced - before.raced)
  check("what they share is still shared", shared > before.shared + 7, shared - before.shared)
  check("changes stay", math.abs(BlzGetUnitArmor(grunt) - plain - 5) < 0.05, BlzGetUnitArmor(grunt))
  local found, all = own(CreateGroup(), DestroyGroup), {} :: {string}
  GroupEnumUnitsInRange(found, 300, 0, 900, nil)
  for i = 0, BlzGroupGetSize(found) - 1 do all[i + 1] = names[BlzGroupUnitAt(found, i)] or "?" end
  table.sort(all)
  local said = table.concat(all, " ")
  check("units are still keys", said == "grunt hero", said)
  check("and so are players", names[GetOwningPlayer(hero)] == "me")
  local place, trees = own(Rect(-64, 536, 64, 664), RemoveRect), ""
  EnumDestructablesInRect(place, nil :: any, function()
    trees ..= names[GetEnumDestructable()] or "?"
  end)
  check("and destructables", trees == "tree", trees)
  KillUnit(grunt)
  wait(0.3)
  check("what waited for him hears it", dead and chats == 1)
  check("no errors", #errors() == 0)
end)
