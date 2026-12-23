local me, foe = Player(0), Player(1)
local loads = event("loads", function(t) TriggerRegisterGameEvent(t, EVENT_GAME_LOADED) end,
  function() return true end)

scene("a saved game goes on where it was", function()
  local hero, grunt = spawn("Hpal", me, at(0, 0)), spawn("ogru", foe, at(600, 0))
  give(grunt, paused, true)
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
  each(function(): {unit} return if alive(grunt) then { grunt } else {} end):run("aura", function(u)
    give(u, armor, 5)
  end)
  died(grunt):on(function() dead = true end)
  during(function() return dead end):run("mourns", function() chats += 1 end)
  local names: {[any]: string} = {}
  names[hero], names[grunt], names[me] = "hero", "grunt", "me"

  -- a panel, which the game forgets as it saves
  local frame: framehandle, sets, clicks = nil :: any, 0, 0
  show(me, {
    kind = "GLUETEXTBUTTON", from = "ScriptDialogButton",
    x = 0.3, y = 0.2, wide = 0.12, high = 0.03,
    text = function() return `{ticks} ticks` end,
    sees = { { set = function(f: framehandle)
      frame = f
      sets += 1
    end, to = 1 } },
    click = function() clicks += 1 end,
  })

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
  local found = near(at(300, 0), 900)
  check("units are still keys", #found == 2 and names[found[1]] ~= nil)
  check("and so are players", names[GetOwningPlayer(hero)] == "me")
  check("the panel is made again", sets == 2 and BlzFrameIsVisible(frame), sets)
  BlzFrameClick(frame)
  wait(0.3)
  check("its button works", clicks == 1, clicks)
  KillUnit(grunt)
  wait(0.3)
  check("what waited for him hears it", dead and chats == 1)
  check("no errors", #errors() == 0)
end)
