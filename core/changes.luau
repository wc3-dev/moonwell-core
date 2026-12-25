-- Numbers that change: what scripts give and multiply adds up, and goes back in any order.

---A number, or something on or off, of anything.
---With `write`, and `read` if the game has that, it is one that the game keeps.
export type Stat<O, T> = {
  name: string, base: T, read: ((O) -> T)?, write: ((O, T) -> ...any)?, [string]: never,
}
type Claim = { value: any, times: boolean }
-- Of a thing, `of`: `base` is the game's own part, `wrote` what was written last, `seen` what it
-- then read as, and `told` whether an error of it was told as the game changed it.
type Held = { stat: Stat<any, any>, claims: {Claim}, [string]: any }
local held: {[any]: {[any]: Held}}, looked: {Held} = {}, {} -- by thing and number, and in a list
-- One that the game keeps is written down once: two would each undo what the other writes.
local named: {[string]: Stat<any, any>}, written: {Stat<any, any>} = {}, {}

-- What it is with all that is claimed, the game's own part of that, and what the game says now.
local function total(h: Held): (any, any, any)
  local base, was, read = h.base, h.seen, h.stat.read
  local is = if read then read(h.of) else was
  -- what the game has changed meanwhile, such as a new level's armor, stays
  if was ~= nil and is ~= was then base = if type(is) == "number" then base + is - was else is end
  if type(base) == "boolean" then
    for _, c in ipairs(h.claims) do if c.value then return true, base, is end end
    return base, base, is
  end
  local sum, product = base, 1
  for _, c in ipairs(h.claims) do if c.times then product *= c.value else sum += c.value end end
  return sum * product, base, is
end

local function settle(h: Held): ()
  local s, was, seen = h.stat, h.wrote, h.seen
  local value, base, is = total(h)
  h.base, h.seen = base, is
  if not s.write or ((seen == nil or is == seen) and value == was) then return end
  -- what a spell of the game's has on isn't turned on too: it would stay on after that
  if s.read and value == is and type(value) == "boolean" then return end
  h.wrote, h.seen = value, nil
  local ok, problem = pcall(s.write, h.of, value)
  if not ok then h.wrote, h.seen = was, is error(problem, 0) end
  -- a script may have changed it again as it was written, and that saw to the rest
  if s.read and h.wrote == value then h.seen = s.read(h.of) end
end

-- The game changes some by itself: a new level's damage counts under what is multiplied, and what a
-- script turns on stays on when a spell of the game's that did so too is over.
local function look(): ()
  local list = looked
  looked = {}
  for _, h in ipairs(list) do
    if #h.claims == 0 or not h.stat.read then continue end
    looked[#looked + 1] = h -- also after an error, whose cause may go
    local ok, problem = pcall(settle, h)
    if not ok and not h.told then h.told = true inner.report(problem, h.stat.name) end
  end
end
detach("numbers", function() waitUntil(look) end)

local function claim(o: any, s: Stat<any, any>, value: any, times: boolean): (any) -> ()
  if s.write and not named[s.name] then named[s.name], written[#written + 1] = s, s end
  if s.write and named[s.name] ~= s then
    error(`two numbers are called {s.name}: write one, and require it`, 2)
  end
  held[o] = held[o] or {}
  local stats, h = held[o], held[o][s]
  if not h then
    local base = if s.read then s.read(o) else s.base
    h = { of = o, stat = s, base = base, wrote = base, seen = base, claims = {} }
    stats[s] = h
  end
  if #h.claims == 0 then looked[#looked + 1] = h end
  -- it begins as one that changes nothing, and so it is again when its value is refused
  local kind, none = type(s.base), if times then 1 else 0
  local mine: Claim = { value = if kind == "number" then none else false, times = times }
  h.claims[#h.claims + 1] = mine
  atEnd(function()
    inner.forget(h.claims, mine)
    settle(h)
    if #h.claims == 0 then stats[s] = nil end
    if next(stats) == nil then held[o] = nil end
  end)
  local function change(now: any, up: number?): ()
    if inner.alone then error(`{s.name}: only one computer would change it`, 2) end
    if type(now) ~= kind then error(`{s.name} takes a {kind}, not {now}`, up or 2) end
    local before = mine.value
    mine.value = now
    if stats[s] ~= h then return end
    local ok, problem = pcall(settle, h)
    if not ok then mine.value = before error(problem, 0) end
  end
  change(value, 3)
  return change
end

---Adds to a number, or turns something on, for as long as the running script lasts.
---Gives a function that changes it meanwhile.
function give<O, T>(to: O, stat: Stat<O, T>, value: T): (T) -> ()
  return claim(to, stat, value, false)
end

---Multiplies a number for as long as the running script lasts, after all that is added.
---Gives a function that changes it meanwhile.
function multiply<O>(to: O, stat: Stat<O, number>, by: number): (number) -> ()
  return claim(to, stat, by, true)
end

---What a number is now, with all that scripts give and multiply.
function get<O, T>(of: O, stat: Stat<O, T>): T
  local h = held[of] and held[of][stat]
  if h then return (total(h)) end
  return if stat.read then stat.read(of) else stat.base
end

---Looks at a thing again that the game has changed by itself: a unit that has turned into another
---type or is gone. It gets again what scripts give it, and nobody waits for what has happened.
function refresh(thing: any): ()
  inner.wake(thing)
  for _, s in ipairs(written) do
    local h = held[thing] and held[thing][s]
    if not h then continue end
    -- one that counts, as pauses do, goes back first, but not when it is off
    if s.write and not s.read and h.wrote ~= s.base then s.write(thing, s.base) end
    h.wrote = if s.read or type(s.base) == "number" then nil else s.base
    settle(h)
  end
end
