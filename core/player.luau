-- What one player sees and what one computer knows. Such code may look at the game, not change it.

type Shown = string | number | (() -> any) -- a value, or a function looked at again and again
export type Frame = {
  kind: string?, from: string?, -- any of the game's frame types, and a template of the game's
  -- the point that is put on the same one of the frame around it, or x to the right and y down
  point: framepointtype?, x: number?, y: number?, wide: number?, high: number?, scale: number?,
  text: Shown?, texture: Shown?, hidden: (boolean | (() -> boolean))?,
  click: ((player: player) -> ())?, parts: {Frame}?, tip: Frame?,
  sees: {{ set: (framehandle, any) -> ...any, to: any }}?, -- any other setting of a frame
  hears: {{ event: frameeventtype, body: (player, string, number) -> () }}?, -- any other event
  [string]: never,
}
type Follow = { frame: framehandle, set: (framehandle, any) -> ...any, to: any, last: any }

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

local BLANK = "UI\\Widgets\\EscMenu\\Human\\blank-background.blp"
-- What is in this frame of the game's can stand anywhere in a wide window.
local function console(): framehandle return BlzGetFrameByName("ConsoleUIBackdrop", 0) end

-- Destroying a frame can crash the game: they are hidden and used again, also by the next code.
-- A frame stays tied to the one it was made in, so it is used again in that one only.
local spare: {[string]: {framehandle}} = inner.frames
local loads = 0 -- a loaded game has lost its frames: then all are made again
inner.hear(function(t) TriggerRegisterGameEvent(t, EVENT_GAME_LOADED) end, "a load", function()
  loads += 1
  for key in next, spare do spare[key] = nil end
end)

local function frame(kind: string, from: string, parent: framehandle): framehandle
  local key, load = `{GetHandleId(parent)} {kind} {from}`, loads
  local pool = spare[key] or {}
  spare[key] = pool
  return own(table.remove(pool) or BlzCreateFrameByType(kind, "mw", parent, from, 0), function(f)
    if load ~= loads then return end
    BlzFrameSetVisible(f, false)
    pool[#pool + 1] = f
  end)
end

-- The game crashes once a second frame gets the same tooltip. So each frame keeps a blank one for
-- good, which the game shows while the mouse is on it, and what a map shows is made in that.
local function tooltip(f: framehandle): framehandle
  local key = "tip " .. GetHandleId(f)
  if not spare[key] then
    local made = BlzCreateFrameByType("BACKDROP", "mw", console(), "", 0)
    BlzFrameSetTexture(made, BLANK, 0, true)
    BlzFrameSetAllPoints(made, f)
    BlzFrameSetLevel(made, 100000)
    BlzFrameSetTooltip(f, made)
    spare[key] = { made }
  end
  return spare[key][1]
end

local function make(p: Frame, parent: framehandle, level: number, scale: number, follow: {Follow})
  local f, owner = frame(p.kind or "BACKDROP", p.from or "", parent), inner.current()
  local point, whole = p.point or FRAMEPOINT_TOPLEFT, scale * (p.scale or 1)
  local own = if p.parts then 1 else whole -- letters in a frame that has a scale would not follow
  BlzFrameClearAllPoints(f)
  BlzFrameSetPoint(f, point, parent, point, (p.x or 0) * scale / own, -(p.y or 0) * scale / own)
  if p.wide and p.high then BlzFrameSetSize(f, p.wide * whole / own, p.high * whole / own) end
  BlzFrameSetScale(f, own)
  BlzFrameSetLevel(f, level) -- a list's later parts are over the earlier ones
  BlzFrameSetVisible(f, true)

  local function see(to: any, set: (framehandle, any) -> ...any)
    if to ~= nil then follow[#follow + 1] = { frame = f, set = set, to = to, last = nil } end
  end
  see(p.texture, function(_, value) BlzFrameSetTexture(f, value, 0, true) end)
  see(p.text, function(_, value) BlzFrameSetText(f, tostring(value)) end)
  see(p.hidden, function(_, value) BlzFrameSetVisible(f, not value) end)
  for _, s in ipairs(p.sees or {}) do see(s.to, s.set) end

  local function hear(event: frameeventtype, body: (player, string, number) -> ())
    inner.hear(function(t) BlzTriggerRegisterFrameEvent(t, f, event) end, "a frame", function()
      local who, text, n = GetTriggerPlayer(), BlzGetTriggerFrameText(), BlzGetTriggerFrameValue()
      if event == FRAMEEVENT_CONTROL_CLICK and GetLocalPlayer() == who then
        BlzFrameSetEnable(f, false) -- else a clicked button keeps the keyboard
        BlzFrameSetEnable(f, true)
      end
      inner.start("click", function() body(who, text, n) end, owner, false)
    end)
  end
  if p.click then hear(FRAMEEVENT_CONTROL_CLICK, p.click :: any) end
  for _, h in ipairs(p.hears or {}) do hear(h.event, h.body) end
  for i, part in ipairs(p.parts or {}) do make(part, f, i, whole, follow) end
  if p.tip then make(p.tip, tooltip(f), 1, whole, follow) end
  return f
end

-- The player's whole window, however wide it is. The game's own frames fill the middle of it.
local WINDOW: Frame = { texture = BLANK, sees = { {
  to = function() return BlzGetLocalClientWidth() / math.max(1, BlzGetLocalClientHeight()) end,
  set = function(f, shape)
    BlzFrameSetAbsPoint(f, FRAMEPOINT_TOPLEFT, 0.4 - 0.3 * shape, 0.6)
    BlzFrameSetAbsPoint(f, FRAMEPOINT_BOTTOMRIGHT, 0.4 + 0.3 * shape, 0)
  end,
} } }

---Shows a frame and its parts to one player for as long as the running script lasts.
function show(player: player, tree: Frame): ()
  each(function() return { loads } end):run("show", function()
    local follow, mine = {} :: {Follow}, GetLocalPlayer() == player
    local window = make(WINDOW, console(), now() // 1, 1, follow) -- the last one shown is on top
    make(tree, window, 1, 1, follow)
    BlzFrameSetVisible(window, mine) -- every computer makes it, and one shows it
    while true do
      for _, f in ipairs(if mine then follow else {}) do
        local ok, value = true, f.to
        if type(value) == "function" then ok, value = locally("look", value) end
        if not ok then f.to = f.last continue end
        if value ~= f.last then f.set(f.frame, value) end
        f.last = value
      end
      wait(0.1)
    end
  end)
end

---- one computer ----

---Does something on one player's computer alone: moves the camera, plays a sound, writes a file.
function only(player: player, act: () -> ()): ()
  if GetLocalPlayer() == player then locally("own", act) end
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
