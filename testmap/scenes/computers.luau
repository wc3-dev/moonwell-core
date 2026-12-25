-- What one computer does and knows by itself.
local plain = require "plain"

local me, other = Player(0), Player(1)

scene("what one computer does can't change the game", function()
  local u = plain.unit("hfoo", me, 0, 0)
  only(me, function() KillUnit(u) end)
  only(me, function() RemoveUnit(u) end)
  only(me, function() give(u, plain.armor, 1) end)
  only(me, function() plain.dies(u):on(function() end) end)
  only(me, function() print(GetRandomInt(1, 2)) end)
  only(me, function() IssueImmediateOrder(u, "stop") end)
  only(me, function() print(GetUnitLoc(u)) end)
  local change, every = give(u, plain.armor, 0), each(function(): {number} return { 1 } end)
  only(me, function() change(5) end)
  only(me, function() every:run("one", function() end) end)
  local told = errors()
  check("each is an error", #told == 9, #told)
  local all = table.concat(told)
  check("that names the function", all:find("RemoveUnit changes the game") ~= nil, all)
  only(me, function() check("he can look", BlzUnitIsAlive(u) and not UnitIsSleeping(u)) end)
  check("the unit lives", plain.lives(u) and get(u, plain.armor) == BlzGetUnitArmor(u))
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

scene("only: a text on the map that one player sees", function()
  local tag = own(CreateTextTag(), DestroyTextTag)
  SetTextTagText(tag, "for you", 0.023)
  SetTextTagVisibility(tag, false)
  only(me, function() SetTextTagVisibility(tag, true) end)
  check("nothing refuses it", #errors() == 0)
end)

scene("only: a scoreboard that one player sees", function()
  local board = own(CreateMultiboard(), DestroyMultiboard)
  MultiboardSetColumnCount(board, 1)
  MultiboardSetRowCount(board, 1)
  local function shown(): string?
    return ask(me, function() return tostring(IsMultiboardDisplayed(board)) end)
  end
  only(me, function() MultiboardDisplay(board, true) end)
  only(other, function() MultiboardDisplay(board, false) end)
  check("I see it, whatever he does", shown() == "true")
  only(me, function() MultiboardDisplay(board, false) end)
  check("and then no more", shown() == "false")
  check("nothing refuses it", #errors() == 0)
end)

scene("ask: long, empty and from one who isn't there", function()
  local parts: {string} = {}
  for i = 1, 300 do parts[i] = i .. (if i % 7 == 0 then '\n"\\ ' else ", ") end
  local text = table.concat(parts)
  local from = now()
  local got = ask(me, function() return text end)
  check("1,476 letters arrive whole", got == text, if got then #got else got)
  check("soon", now() - from < 0.5, now() - from)
  local letters = ("aåäöĀ€😀"):rep(60)
  local same = ask(me, function() return letters end)
  check("letters of several bytes too", same == letters, same)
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

scene("a text on one player's screen, as the manual writes it", function()
  local hero = plain.unit("Hpal", me, 0, 0)
  local function show(): ()
    local screen = BlzGetOriginFrame(ORIGIN_FRAME_GAME_UI, 0)
    local life = BlzGetFrameByName("life", 0)
      or BlzCreateFrameByType("TEXT", "life", screen, "", 0)
    BlzFrameSetAbsPoint(life, FRAMEPOINT_TOPLEFT, 0.05, 0.5)
    own(life, function() BlzFrameSetVisible(life, false) end)
    while true do
      only(me, function()
        BlzFrameSetText(life, "Life " .. GetWidgetLife(hero))
        BlzFrameSetVisible(life, true)
      end)
      wait(0.1)
    end
  end
  local first = run("a while", show)
  SetWidgetLife(hero, 200)
  wait(0.2)
  local life = BlzGetFrameByName("life", 0)
  local text = ask(me, function() return BlzFrameGetText(life) end) or ""
  local told = tonumber(text:match("^Life (.+)$")) or 0
  check("it follows his life", told >= 200 and told < 205, text)
  local function seen(): string?
    return ask(me, function() return tostring(BlzFrameIsVisible(life)) end)
  end
  check("and is seen", seen() == "true")
  stop(first)
  check("it goes with its script", seen() == "false")
  run("again", show)
  wait(0.1)
  check("the same one is shown again", BlzGetFrameByName("life", 0) == life)
  check("and seen", seen() == "true")
end)
