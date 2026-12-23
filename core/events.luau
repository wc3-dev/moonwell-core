-- Things that happen: the game's events and a map's own.

---Something that can happen, to a certain unit or by it, or at all.
export type Happening<T> = {
  on: (self: Happening<T>, body: (T) -> ()) -> (),
  wait: (self: Happening<T>) -> T,
  ends: (self: Happening<T>) -> (),
}
export type Event<T> = (to: any, by: any) -> Happening<T>
export type Tells = playerunitevent | {playerunitevent} | (trigger) -> ()
export type Wound = { target: unit, source: unit?, attack: boolean, amount: number }
export type Hit = Wound & { plus: number, times: number }
export type Death = { unit: unit, killer: unit? }

type Listeners = {[any]: {{ hear: (any) -> (), by: any, once: boolean?, gone: boolean }}}
type Record = {
  name: string, to: Listeners, by: Listeners,
  start: (() -> ())?, -- begins to hear the game, when somebody listens
  past: ((any) -> any)?, -- what has happened to a thing already, if that counts
}
local RECORD, ANY = {}, {} -- an event called with RECORD gives what the core keeps of it

local Happening = {}
Happening.__index = Happening

-- One that asks for both is kept under `to`, and looks at `by` when it happens.
function Happening.listen(self: any, hear: (any) -> (), once: boolean?): () -> ()
  if inner.mode ~= "game" then error(`{self.record.name}: only one computer would hear it`, 3) end
  local r: Record, to, by = self.record, self.to, self.by
  local begin = r.start
  r.start = nil
  if begin then inner.start(r.name, begin, inner.world, true) end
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
    inner.start(name, function() body(what) end, owner, false)
  end))
end

local function past(self: any): any
  local see: ((any) -> any)? = self.record.past
  return if see and self.to ~= nil and self.by == nil then see(self.to) else nil
end

function Happening.wait(self: any): any
  local s, already = inner.sleep(), past(self)
  if already then return already end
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
  local s = inner.current()
  if past(self) then return stop(s) end
  atEnd(self:listen(function() stop(s) end, true))
end

---Hears the game, for as long as the running script lasts.
function inner.hear(from: Tells, name: string, heard: () -> ()): ()
  local t = own(CreateTrigger(), DestroyTrigger)
  if type(from) == "function" then
    from(t)
  else
    for _, kind in ipairs(if type(from) == "table" then from else { from }) do
      for i = 0, 27 do TriggerRegisterPlayerUnitEvent(t, Player(i), kind, nil) end
    end
  end
  TriggerAddCondition(t, Condition(function()
    inner.safely(name, heard)
    return false :: any
  end))
end

---Makes an event. `heard` gives what happened, to whom and by whom, each time the game tells it.
---Without `from` and `heard` it is one that only the map tells, with `happen`.
function event<T>(name: string, from: Tells?, heard: (() -> (T?, ...any))?): Event<T>
  local r: Record = { name = name, to = {}, by = {}, start = nil, past = nil }
  local function made(to: any, by: any): any
    return if to == RECORD then r else setmetatable({ record = r, to = to, by = by }, Happening)
  end
  if from and heard then
    function r.start()
      inner.hear(from, name, function()
        local what, to, by = heard()
        if what ~= nil then happen(made, what, to, by) end
      end)
    end
  end
  return made
end

---Tells everyone who listens that it happened, to one thing and by another.
function happen<T>(event: Event<T>, what: T, to: any, by: any): ()
  local r = event(RECORD) :: any
  for _, list in ipairs { r.to[to] or {}, r.by[by] or {}, r.to[ANY] or {} } do
    for _, l: any in ipairs { table.unpack(list) } do
      if not l.gone and (l.by == nil or l.by == by) then l.hear(what) end
    end
  end
end

---Runs all the bodies until the first returns, ends the others, and gives its number.
---Gives 0 when all of them ended before they returned.
function race(...: () -> ()): number
  local first, left, parts = 0, select("#", ...), {} :: {Script}
  local over = event("race") :: Event<number>
  for i, body in ipairs { ... } do
    if first > 0 then break end
    parts[i] = run("race " .. i, function()
      atEnd(function()
        left -= 1
        happen(over, i)
      end)
      body()
      if first == 0 then first = i end
    end)
  end
  while first == 0 and left > 0 do over():wait() end
  for _, part in ipairs(parts) do stop(part) end
  return first
end

---- what happens to units ----

type OfUnit<T> = (unit: unit?, by: unit?) -> Happening<T>

---A unit dies.
died = event("died", EVENT_PLAYER_UNIT_DEATH, function()
  local unit, killer = GetTriggerUnit(), GetKillingUnit()
  return { unit = unit, killer = killer } :: Death, unit, killer
end) :: OfUnit<Death>
local deaths: Record = (died :: any)(RECORD)

-- Whoever waits for the death of a unit that is dead or removed would wait forever.
function deaths.past(u: unit): Death?
  return if alive(u) then nil else { unit = u, killer = nil }
end
function inner.removed(u: unit): ()
  for _, l in ipairs { table.unpack(deaths.to[u] or {}) } do
    if l.once and not l.gone then l.hear({ unit = u }) end
  end
end

-- A hit has three moments, so that what scripts do to it gives the same result in any order.
-- The game tells the last two with one event, so that `hurt` always comes after `wound`.

---A unit is about to be hurt, before armor: add to `plus` and multiply `times`.
hit = event("hit") :: OfUnit<Hit>
---Armor has taken its part: a shield takes from `amount`.
wound = event("wound") :: OfUnit<Wound>
---The unit has lost this much life.
hurt = event("hurt") :: OfUnit<Wound>

local moments: {any} = { hit, wound, hurt }
local function begin(): ()
  for _, moment in ipairs(moments) do moment(RECORD).start = nil end
  local function hear(kind: playerunitevent, first: any, last: any): ()
    inner.hear(kind, "a hit", function()
      local was = GetEventDamage()
      local h: Hit = {
        target = BlzGetEventDamageTarget(), source = GetEventDamageSource(),
        attack = BlzGetEventIsAttack(), amount = was, plus = 0, times = 1,
      }
      happen(first, h, h.target, h.source)
      local now = (h.amount + h.plus) * h.times
      if now ~= was then BlzSetEventDamage(now) end
      if last then happen(last, h, h.target, h.source) end
    end)
  end
  hear(EVENT_PLAYER_UNIT_DAMAGING, hit)
  hear(EVENT_PLAYER_UNIT_DAMAGED, wound, hurt)
end
for _, moment in ipairs(moments) do moment(RECORD).start = begin end
