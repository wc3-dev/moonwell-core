-- What one computer does or knows by itself. Such code may look at the game, not change it.

inner.alone = false -- whether what runs now runs on one computer only

-- An error here happens on that computer only, so it must not end a script there.
local function alone(act: () -> any): any
  inner.alone = true
  local ok, value = pcall(act)
  inner.alone = false
  if not ok then inner.report(value, "on one computer") end
  return if ok then value else nil
end

---Does something on one player's computer alone: moves the camera, plays a sound, writes a file.
function only(player: player, act: () -> ()): ()
  if GetLocalPlayer() == player then alone(act) end
end

local asked, parts = 0, {} :: {[string]: string?}
-- One message holds 255 letters: a longer answer comes in parts, each with whether more follow.
local answer = event("answer", function(t)
  for i = 0, 27 do BlzTriggerRegisterPlayerSyncEvent(t, Player(i), "mw", false) end
end, function(): (string?, string?)
  local id, left, text = BlzGetTriggerSyncData():match("^(%S+) (%d) (.*)$")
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
  local id, text = `{inner.plays}.{asked}`, nil :: string? -- not one of the map as it was before
  if GetLocalPlayer() == player then
    local whole = tostring(alone(see) or "")
    repeat
      local cut = 200 -- or less, so that no letter of several bytes is split
      while cut > 196 and (whole:byte(cut + 1) or 0) // 64 == 2 do cut -= 1 end
      BlzSendSyncData("mw", `{id} {if #whole > cut then 1 else 0} {whole:sub(1, cut)}`)
      whole = whole:sub(cut + 1)
    until whole == ""
  end
  race(function() text = answer(id):wait() end, function() waitUntil(gone) end)
  return text
end
