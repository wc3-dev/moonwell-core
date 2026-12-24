-- Plays the map as one of two different players, and tells the state of the game twice a second.
-- The tool plays it as the other one too and compares. In a network game both computers play the
-- whole map, and all that may differ is what each player sees.
local mw = ...
local BEGIN = 60 -- beats of 0.05 seconds since the map opened

---The second player's computer has another player at it, and other things in its memory.
local function another(): ()
  local all = _G :: any
  local second = Player(1)
  for i = 23, 1, -1 do
    if GetPlayerController(Player(i)) == MAP_CONTROL_USER then second = Player(i) end
  end
  all.GetLocalPlayer = function() return second end
  local junk: any = {}
  for i = 1, 3000 + os.time() % 4001 do
    junk[-i] = if i % 2 == 0 then { i } else ("x"):rep(i % 41) .. i
  end
  TimerStart(CreateTimer(), 0.1, true, function()
    for i = 1, 40 + math.floor(os.clock() * 1000) % 60 do junk[i] = { i, ("junk"):rep(i), {} } end
  end)
end

local function code(id: number): string return ("%s"):format(string.pack(">I4", id)) end

---What the game is like now, in parts: the time, a few sums, and each unit and item.
local function state(map: any): string
  local gold, scripts = 0, 0
  local function count(s: any): ()
    for _, part: any in ipairs(s.made) do
      if type(part) ~= "table" then continue end
      scripts += 1
      count(part)
    end
  end
  count(map.inner.world)
  for i = 0, 23 do
    gold += GetPlayerState(Player(i), PLAYER_STATE_RESOURCE_GOLD)
    gold += GetPlayerState(Player(i), PLAYER_STATE_RESOURCE_LUMBER)
  end
  local chance = GetRandomInt(0, 1000000000)
  local parts = {
    ("%.1f"):format(map.core.now()),
    `chance {chance}, {scripts} scripts, gold and lumber {gold}`,
  }

  local all, everywhere = CreateGroup(), GetWorldBounds()
  for i = 0, 27 do
    GroupEnumUnitsOfPlayer(all, Player(i), nil)
    for at = 0, BlzGroupGetSize(all) - 1 do
      local u = BlzGroupUnitAt(all, at)
      local where = ("at %.9g, %.9g, facing %.9g"):format(
        GetUnitX(u), GetUnitY(u), GetUnitFacing(u))
      local has = ("life %.9g, mana %.9g, speed %.9g"):format(
        GetWidgetLife(u), GetUnitState(u, UNIT_STATE_MANA), GetUnitMoveSpeed(u))
      parts[#parts + 1] =
        `{code(GetUnitTypeId(u))} of player {i + 1} {where}, {has}, order {GetUnitCurrentOrder(u)}`
    end
  end
  EnumItemsInRect(everywhere, nil, function()
    local i = GetEnumItem()
    local where = ("at %.9g, %.9g"):format(GetItemX(i), GetItemY(i))
    parts[#parts + 1] = `item {code(GetItemTypeId(i))} {where}`
  end)
  DestroyGroup(all)
  RemoveRect(everywhere)
  return table.concat(parts, ";")
end

---Plays the map, or scenes. `answers` holds what the first player's computer answered to `ask`: the
---second one gets the same, at the same moment.
function mw.twin(id: number, scenes: string, seconds: number, answers: any): ()
  if answers then another() end
  local count, ready = 0, mw.ready
  function mw.ready(map: any): ()
    ready(map)
    rawset(map.names, "ask", function(player: player, see: () -> any): string?
      local there = GetPlayerSlotState(player) == PLAYER_SLOT_STATE_PLAYING
      if not there or GetPlayerController(player) ~= MAP_CONTROL_USER then return nil end
      count += 1
      local text: string = if answers then answers[count] or "" else ""
      if not answers then
        map.core.only(player, function() text = tostring(see()) end)
        mw.tell(`\1answer {(text:gsub("\n", "\1"))}`)
      end
      map.core.wait(0.1)
      return text
    end)
    map.inner.start("state", function()
      repeat
        map.core.wait(0.5)
        mw.tell("\1state " .. state(map))
      until scenes == "" and map.core.now() >= seconds
      mw.answer(id, "over")
    end, map.inner.world, true)
  end
  -- Both games begin at the same moment of the game's time, else the units would be a step apart.
  local step = mw.step
  if mw.beat >= BEGIN then error("the game was slow to open: try again", 0) end
  function mw.step(): ()
    if mw.beat > BEGIN then
      step()
    elseif mw.beat == BEGIN and scenes ~= "" then
      mw.scenes(id, scenes)
    elseif mw.beat == BEGIN then
      SetRandomSeed(7)
      mw.play(0)
    end
  end
end
