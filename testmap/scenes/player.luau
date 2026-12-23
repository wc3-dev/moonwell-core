local BACK = "UI\\Widgets\\ToolTips\\Human\\human-tooltip-background.blp"
local me, other = Player(0), Player(1)

scene("a panel follows the game, for the one who sees it", function()
  local hero = spawn("Hpal", me, at(0, 0))
  local looks, bar: framehandle, shown = 0, nil :: any, 0
  local function count(f: framehandle, value: number): ()
    bar = f
    shown = value
    BlzFrameSetSize(f, value, 0.012)
  end
  local view = run("view", function()
    show(me, { texture = BACK, x = 0.25, y = 0.12, wide = 0.26, high = 0.12, parts = {
      {
        x = 0.02, y = 0.02, wide = 0.2, high = 0.012,
        texture = "ReplaceableTextures\\TeamColor\\TeamColor06.blp",
        sees = { { set = count, to = function()
          return 0.2 * GetWidgetLife(hero) / BlzGetUnitMaxHP(hero)
        end } },
      },
      { kind = "TEXT", x = 0.02, y = 0.04, wide = 0.2, high = 0.012, text = function()
        looks += 1
        return ("%.0f life"):format(GetWidgetLife(hero))
      end },
    } })
    wait(99)
  end)
  wait(0.3)
  check("the bar is full", math.abs(shown - 0.2) < 0.001, shown)
  SetWidgetLife(hero, BlzGetUnitMaxHP(hero) / 2)
  wait(0.3)
  check("it follows his life", math.abs(shown - 0.1) < 0.003, shown)
  check("it is looked at ten times a second", looks >= 5 and looks <= 8, looks)
  check("it can be seen", BlzFrameIsVisible(bar))
  stop(view)
  check("and is gone with its script", not BlzFrameIsVisible(bar))
end)

scene("a panel of another player's is not seen here", function()
  local frame: framehandle?, set = nil, 0
  local function mark(f: framehandle): () frame, set = f, set + 1 end
  show(other, { texture = BACK, wide = 0.1, high = 0.05, sees = { { set = mark, to = 1 } } })
  wait(0.3)
  check("nothing of it is looked at", frame == nil and set == 0, set)
end)

scene("what is in a frame is hidden with it", function()
  local hidden = false
  local inside, tip: framehandle, framehandle = nil :: any, nil :: any
  show(me, { texture = BACK, x = 0.3, y = 0.3, wide = 0.1, high = 0.05,
    hidden = function() return hidden end, parts = {
      {
        kind = "TEXT", wide = 0.1, high = 0.02, text = "inside",
        sees = { { set = function(f: framehandle) inside = f end, to = 1 } },
        tip = { texture = BACK, wide = 0.1, high = 0.05, sees = {
          { set = function(f: framehandle) tip = f end, to = 1 },
        } },
      },
    } })
  wait(0.2)
  check("it can be seen", BlzFrameIsVisible(inside))
  check("a tooltip only with the mouse there", not BlzFrameIsVisible(tip))
  hidden = true
  wait(0.2)
  check("it is hidden with the frame", not BlzFrameIsVisible(inside))
  hidden = false
  wait(0.2)
  check("and comes back with it", BlzFrameIsVisible(inside))
end)

scene("a scale and a point of a frame", function()
  local frames: {framehandle} = {}
  local function keep(i: number): any
    return { { set = function(f: framehandle) frames[i] = f end, to = 1 } }
  end
  show(me, {
    texture = BACK, point = FRAMEPOINT_TOPRIGHT, x = -0.01, y = 0.1, wide = 0.1, high = 0.05,
    scale = 2, sees = keep(1), parts = {
      { texture = BACK, x = 0.01, y = 0.01, wide = 0.02, high = 0.02, sees = keep(2), parts = {
        { texture = BACK, wide = 0.01, high = 0.01, sees = keep(3) },
      } },
    },
  })
  wait(0.2)
  local function wide(i: number): number return BlzFrameGetWidth(frames[i]) end
  check("the frame is twice as wide", math.abs(wide(1) - 0.2) < 0.001, wide(1))
  check("so is what is in it", math.abs(wide(2) - 0.04) < 0.001, wide(2))
end)

scene("a button plays a script for everyone", function()
  local clicks, who: player?, button: framehandle = 0, nil, nil :: any
  show(me, {
    kind = "GLUETEXTBUTTON", from = "ScriptDialogButton",
    x = 0.3, y = 0.2, wide = 0.12, high = 0.03,
    text = function() return "Clicked " .. clicks end,
    sees = { { set = function(f: framehandle) button = f end, to = 1 } },
    click = function(player)
      who = player
      wait(0.1)
      clicks += 1
    end,
  })
  wait(0.2)
  BlzFrameClick(button)
  race(function() waitUntil(function() return clicks > 0 end) end, function() wait(2) end)
  check("once, by me", clicks == 1 and who == me, clicks)
end)

scene("what only looks can't change the game", function()
  local u = spawn("hfoo", me, at(0, 0))
  show(me, { kind = "TEXT", wide = 0.1, high = 0.02, text = function()
    KillUnit(u)
    return "x"
  end })
  only(me, function() RemoveUnit(u) end)
  only(me, function() give(u, armor, 1) end)
  only(me, function() died(u):on(function() end) end)
  wait(0.15)
  local told = errors()
  check("each is an error", #told == 4, #told)
  local all = table.concat(told)
  check("that names the function", all:find("RemoveUnit changes the game") ~= nil, all)
  check("the unit lives", alive(u))
end)

scene("what differs between computers is only read there", function()
  local values: {[string]: () -> number} = { clock = os.clock, camera = GetCameraTargetPositionX }
  for name, read in values do
    local ok, why = pcall(read)
    local told = tostring(why):find("differs from computer to computer")
    check(name .. " is refused", not ok and told ~= nil, why)
    local got = ask(me, function() return ("%.0f"):format(read()) end)
    check(name .. " can be asked for", tonumber(got) ~= nil, got)
  end
end)

scene("only: one player's camera", function()
  only(me, function() SetCameraPosition(300, 200) end)
  only(other, function() SetCameraPosition(-900, -900) end)
  wait(0.1)
  local x = tonumber(ask(me, function() return tostring(GetCameraTargetPositionX()) end) or "") or 0
  check("mine moves, and his does not move mine", math.abs(x - 300) < 1, x)
end)

scene("ask: long, empty and from one who isn't there", function()
  local parts: {string} = {}
  for i = 1, 300 do parts[i] = i .. (if i % 7 == 0 then '\n"\\ ' else ", ") end
  local text = table.concat(parts)
  local from = now()
  local got = ask(me, function() return text end)
  check("1,476 letters arrive whole", got == text, if got then #got else got)
  check("soon", now() - from < 0.5, now() - from)
  check("an empty one too", ask(me, function() return "" end) == "")
  check("nobody answers for him", ask(other, function() return "x" end) == nil)
end)

scene("a save file on one player's computer", function()
  local file, tip = "mw\\save-test.txt", FourCC("AHtb")
  local parts: {string} = {}
  for i = 1, 60 do parts[i] = `level {i};` end
  local text = table.concat(parts)
  only(me, function() -- a file that puts the text in a tooltip when it is read
    PreloadGenClear()
    PreloadGenStart()
    for i = 0, #text // 200 do
      local part = text:sub(i * 200 + 1, i * 200 + 200)
      Preload(`")\ncall BlzSetAbilityTooltip('AHtb', "{part}", {i})\n//`)
    end
    PreloadGenEnd(file)
  end)
  wait(0.2)
  local got = ask(me, function()
    Preloader(file)
    local read = ""
    for i = 0, #text // 200 do read ..= BlzGetAbilityTooltip(tip, i) end
    return read
  end)
  check("it comes back, for everyone", got == text, got)
end)
