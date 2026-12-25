-- Things that happen: the game's events and a map's own.

---Something that can happen, to a certain thing or by it, or at all.
export type Happening<T> = {
  on: (self: Happening<T>, body: (T) -> ()) -> (),
  wait: (self: Happening<T>) -> T,
  ends: (self: Happening<T>) -> (),
}
export type Event<T> = (to: any, by: any) -> Happening<T>
export type Tells = playerunitevent | {playerunitevent} | (trigger) -> ()

type Listeners = {[any]: {{ hear: (any) -> (), by: any, once: boolean?, gone: boolean }}}
type Record = {
  name: string, to: Listeners, by: Listeners,
  start: (() -> ())?, -- begins to hear the game, when somebody listens
  stays: boolean, -- and goes on when nobody does any more
  past: ((any) -> any)?, -- what has happened to a thing already, if that counts
}
local RECORD, ANY = {}, {} -- an event called with RECORD gives what the core keeps of it

local Happening = {}
Happening.__index = Happening

-- One that asks for both is kept under `to`, and looks at `by` when it happens.
function Happening.listen(self: any, hear: (any) -> (), once: boolean?): () -> ()
  if inner.alone then error(`{self.record.name}: only one computer would hear it`, 3) end
  local r: Record, to, by = self.record, self.to, self.by
  local begin = r.start
  r.start = nil
  if begin then inner.start(r.name, begin, inner.world, r.stays) end
  local index = if to == nil and by ~= nil then r.by else r.to
  local key = if to ~= nil then to elseif by ~= nil then by else ANY
  local list, me = index[key] or {}, { hear = hear, by = by, once = once, gone = false }
  index[key] = list
  list[#list + 1] = me
  return function()
    me.gone = true
    inner.forget(list, me)
    if #list == 0 and index[key] == list then index[key] = nil end
  end
end

function Happening.on(self: any, body: (any) -> ()): ()
  local name, owner = self.record.name, inner.current()
  atEnd(self:listen(function(what)
    if not owner.over then inner.start(name, function() body(what) end, owner, false) end
  end))
end

local function past(self: any): any
  local see: ((any) -> any)? = self.record.past
  return if see and self.to ~= nil and self.by == nil then see(self.to) else nil
end

function Happening.wait(self: any): any
  local s, already = inner.sleep(), past(self)
  if already ~= nil then return already end
  local turn, quit = s.turn, nil :: any
  quit = self:listen(function(what)
    if s.over or s.turn ~= turn then return end
    quit()
    inner.resume(s, what)
  end, true)
  s.made[#s.made + 1] = quit
  local what = coroutine.yield()
  inner.forget(s.made, quit)
  return what
end

function Happening.ends(self: any): ()
  if inner.alone then error(`{self.record.name}: only one computer would end it`, 2) end
  local s = inner.current()
  if s == inner.world then error("only a script can end", 2) end
  if s.over or past(self) ~= nil then return stop(s) end
  atEnd(self:listen(function() inner.stop(s) end, true))
end

-- Whether so many calls still fit inside of those that are running. The game's Lua takes 200, and
-- the game drops without a word what comes after them.
local function room(calls: number): boolean
  return calls == 0 or select(2, pcall(room, calls - 1)) == true
end

local lasting: {Record} = {} -- those that count when they have happened already

---Makes an event. `heard` gives what happened, to whom and by whom, each time the game tells it.
---Without `from` and `heard` it is one that only the map tells, with `happen`. `past` gives what
---has happened to a thing already: whoever waits for that doesn't wait then.
function event<T>(
  name: string, from: Tells?, heard: (() -> (T?, ...any))?, past: ((any) -> T?)?
): Event<T>
  if from and not heard then error(`{name}: a function must give what happened`, 2) end
  -- One that a script makes, such as for a unit that it is about, hears the game only for as long
  -- as somebody listens: a map may make any number of those.
  local r: Record = { name = name, to = {}, by = {}, start = nil, past = past,
    stays = inner.current() == inner.world }
  local function made(...: any): any
    local to, by = ...
    if to == RECORD then return r end
    local none = to == nil and by == nil and select("#", ...) > 0
    if none then error(`{name}: there is nothing to hear of: the game has not made it`, 2) end
    return setmetatable({ record = r, to = to, by = by }, Happening)
  end
  local function begin(): ()
    if from and heard then
      -- Until its condition is destroyed too, the game holds on to all that the function knows:
      -- after a save that is the whole map as it was before.
      local tells = own(Condition(function()
        inner.safely(name, function()
          local what, to, by = heard()
          if what == nil then return end
          local function tell(): () happen(made, what :: any, to, by) end
          -- where one death brings the next, some are told a moment later
          if room(30) then tell() else detach(name, function() wait(0) tell() end) end
        end)
        return false :: any
      end), DestroyCondition)
      local t = own(CreateTrigger(), DestroyTrigger)
      local kinds = if type(from) == "table" then from else { from :: any }
      if type(from) == "function" then kinds = {} from(t) end
      for _, kind in ipairs(kinds) do
        for i = 0, 27 do TriggerRegisterPlayerUnitEvent(t, Player(i), kind, nil) end
      end
      TriggerAddCondition(t, tells)
    end
    if r.stays then return end
    if past then lasting[#lasting + 1] = own(r, function() inner.forget(lasting, r) end) end
    repeat wait(0.1) until next(r.to) == nil and next(r.by) == nil
    r.start = begin
  end
  r.start = if from or past then begin else nil
  if past and r.stays then lasting[#lasting + 1] = r end -- they are told in this order
  return made
end

---Tells everyone who listens that it happened, to one thing and by another.
function happen<T>(event: Event<T>, what: T, to: any, by: any): ()
  local r, all = event(RECORD) :: any, {} :: {any}
  for _, list in ipairs { r.to[to] or {}, r.by[by] or {}, r.to[ANY] or {} } do
    for _, l in ipairs(list) do all[#all + 1] = l end -- who comes meanwhile hears the next one
  end
  for _, l in ipairs(all) do if not l.gone and (l.by or by) == by then l.hear(what) end end
end

---Tells whoever waits for something that has happened to this thing already.
function inner.wake(of: any): ()
  for _, r in ipairs(lasting) do
    for _, l in ipairs { table.unpack(r.to[of] or {}) } do
      local what = if l.once and not l.gone and l.by == nil then (r.past :: any)(of) else nil
      if what ~= nil then l.hear(what) end
    end
  end
end

---Runs all the bodies until the first returns, ends the others, and gives its number.
---Gives 0 when all of them ended before they returned.
function race(...: () -> ()): number
  local first, left, parts = 0, 0, {} :: {Script}
  local over = event("race") :: Event<number>
  for i, body in ipairs { ... } do
    if first > 0 then break end
    left += 1
    parts[i] = run("race " .. i, function()
      atEnd(function() left -= 1 happen(over, i) end)
      body()
      if first == 0 then first = i end
    end)
  end
  while first == 0 and left > 0 do over():wait() end
  for _, part in ipairs(parts) do stop(part) end
  return first
end
