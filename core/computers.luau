-- What one computer does or knows by itself. Such code may look at the game, not change it.

inner.alone = false -- whether what runs now runs on one computer only

-- An error here happens on that computer only, so it must not end a script there.
local function alone(act: () -> any): any
  inner.alone = true
  local ok, value = pcall(act)
  inner.alone = false
  if ok then return value end
  inner.report(value, "on one computer")
  return nil
end

---Does something on one player's computer alone: moves the camera, plays a sound, writes a file.
function only(player: player, act: () -> ()): ()
  if GetLocalPlayer() == player then alone(act) end
end

local asked, parts = 0, {} :: {[string]: string?}
-- One message holds 255 letters: a longer answer comes in parts, each with how many are left.
local answer = event("answer", function(t)
  for i = 0, 27 do BlzTriggerRegisterPlayerSyncEvent(t, Player(i), "mw", false) end
end, function(): (string?, string?)
  local id, left, text = BlzGetTriggerSyncData():match("^(%d+) (%d+) (.*)$")
  if not id or not text then return nil, nil end
  local whole = (parts[id] or "") .. text
  parts[id] = if left == "0" then nil else whole
  return if left == "0" then whole else nil, id
end)

---Asks one player's computer, and waits until every computer has the same answer.
---Gives nil if the player isn't there or leaves.
function ask(player: player, see: () -> string): string?
  local function gone()
    return GetPlayerSlotState(player) ~= PLAYER_SLOT_STATE_PLAYING
      or GetPlayerController(player) ~= MAP_CONTROL_USER
  end
  if gone() then return nil end
  asked += 1
  local id, text = tostring(asked), nil :: string?
  if GetLocalPlayer() == player then
    local whole = tostring(alone(see) or "")
    for left = math.max(0, (#whole - 1) // 200), 0, -1 do
      BlzSendSyncData("mw", `{id} {left} {whole:sub(1, 200)}`)
      whole = whole:sub(201)
    end
  end
  race(function() text = answer(id):wait() end, function() waitUntil(gone) end)
  return text
end
