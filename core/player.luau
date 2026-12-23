-- What one player sees and what one computer knows. Such code may look at the game, not change it.

type Shown = string | number | (() -> any) -- a value, or a function looked at again and again
export type Frame = {
  kind: string?, from: string?, -- any of the game's frame types, and a template of the game's
  x: number?, y: number?, wide: number?, high: number?, scale: number?,
  text: Shown?, texture: Shown?, hidden: (boolean | (() -> boolean))?,
  click: ((player: player) -> ())?, parts: {Frame}?,
  sees: {{ set: (framehandle, any) -> ...any, to: any }}?, -- any other setting of a frame
  hears: {{ event: frameeventtype, body: (player, string, number) -> () }}?, -- any other event
  [string]: never,
}
type Follow = { frame: framehandle, set: (framehandle, any) -> ...any, to: any, last: any }

local LocalPlayer = GetLocalPlayer

-- What the code that runs now may do: "game" all but tell computers apart, "look" only look,
-- "own" look, and act on this computer alone.
inner.mode = "game"

-- An error here happens on one computer only, so it must not end a script there.
local function locally(mode: string, act: () -> any): (boolean, any)
  local before = inner.mode
  inner.mode = mode
  local ok, value = pcall(act)
  inner.mode = before
  if not ok then inner.report(value, "on one computer") end
  return ok, value
end

---- frames ----

-- Destroying a frame can crash the game: they are hidden and used again, also by the next code.
local spare: {[string]: {framehandle}} = inner.frames
local loads = 0 -- a loaded game has lost its frames: then all are made again
inner.hear(function(t) TriggerRegisterGameEvent(t, EVENT_GAME_LOADED) end, "a load", function()
  loads += 1
  for key in next, spare do spare[key] = nil end
end)

local function frame(kind: string, from: string): framehandle
  local key, load = kind .. " " .. from, loads
  local pool = spare[key] or {}
  spare[key] = pool
  local screen = BlzGetOriginFrame(ORIGIN_FRAME_GAME_UI, 0)
  return own(table.remove(pool) or BlzCreateFrameByType(kind, "mw", screen, from, 0), function(f)
    if load ~= loads then return end
    BlzFrameSetVisible(f, false)
    pool[#pool + 1] = f
  end)
end

local function make(p: Frame, parent: framehandle, mine: boolean, follow: {Follow}): ()
  local f, owner = frame(p.kind or "BACKDROP", p.from or ""), inner.current()
  BlzFrameClearAllPoints(f)
  BlzFrameSetPoint(f, FRAMEPOINT_TOPLEFT, parent, FRAMEPOINT_TOPLEFT, p.x or 0, -(p.y or 0))
  if p.wide and p.high then BlzFrameSetSize(f, p.wide, p.high) end
  BlzFrameSetScale(f, p.scale or 1)
  BlzFrameSetVisible(f, mine)

  local function see(to: any, set: (framehandle, any) -> ...any)
    if to ~= nil then follow[#follow + 1] = { frame = f, set = set, to = to, last = nil } end
  end
  see(p.texture, function(_, value) BlzFrameSetTexture(f, value, 0, true) end)
  see(p.text, function(_, value) BlzFrameSetText(f, tostring(value)) end)
  see(p.hidden, function(_, value) BlzFrameSetVisible(f, not value) end)
  for _, s in ipairs(p.sees or {}) do see(s.to, s.set) end

  local function hear(event: frameeventtype, body: (player, string, number) -> ())
    inner.hear(function(t) BlzTriggerRegisterFrameEvent(t, f, event) end, "a frame", function()
      local who, text = GetTriggerPlayer(), BlzGetTriggerFrameText()
      local value = BlzGetTriggerFrameValue()
      if event == FRAMEEVENT_CONTROL_CLICK and LocalPlayer() == who then
        BlzFrameSetEnable(f, false) -- else a clicked button keeps the keyboard
        BlzFrameSetEnable(f, true)
      end
      inner.start("click", function() body(who, text, value) end, owner, false)
    end)
  end
  if p.click then hear(FRAMEEVENT_CONTROL_CLICK, p.click :: any) end
  for _, h in ipairs(p.hears or {}) do hear(h.event, h.body) end
  for _, part in ipairs(p.parts or {}) do make(part, f, mine, follow) end
end

---Shows a frame and its parts to one player for as long as the running script lasts.
function show(player: player, tree: Frame): ()
  run("show", function()
    while true do
      local load, follow, mine = loads, {} :: {Follow}, LocalPlayer() == player
      local frames = inner.start("frames", function() -- every computer makes them, one shows them
        make(tree, BlzGetOriginFrame(ORIGIN_FRAME_WORLD_FRAME, 0), mine, follow)
      end, inner.current(), true)
      while load == loads do
        for _, f in ipairs(if mine then follow else {}) do
          local ok, value = true, f.to
          if type(value) == "function" then ok, value = locally("look", value) end
          if not ok then f.to = f.last continue end
          if value ~= f.last then f.set(f.frame, value) end
          f.last = value
        end
        wait(0.1)
      end
      stop(frames)
    end
  end)
end

---- one computer ----

---Does something on one player's computer alone: moves the camera, plays a sound, writes a file.
function only(player: player, act: () -> ()): ()
  if LocalPlayer() == player then locally("own", act) end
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
  if LocalPlayer() == player then
    local ok, value = locally("own", see)
    local whole = if ok then tostring(value) else ""
    for left = math.max(0, (#whole - 1) // 200), 0, -1 do
      BlzSendSyncData("mw", `{id} {left} {whole:sub(1, 200)}`)
      whole = whole:sub(201)
    end
  end
  race(function() text = answer(id):wait() end, function() waitUntil(gone) end)
  return text
end
