-- Numbers that change: what scripts give and multiply adds up, and goes back in any order.

---A number, or something on or off, of anything.
---With `write`, and `read` if the game has that, it is one that the game keeps.
export type Stat<O, T> = {
  name: string, base: T, read: ((O) -> T)?, write: ((O, T) -> ...any)?, [string]: never,
}
type Claim = { value: any, times: boolean }
-- `base` is the game's own part, `wrote` what was written last, `seen` what it then read as
type Held = { base: any, wrote: any, seen: any, claims: {Claim} }
local held: {[any]: {[any]: Held}} = {}
-- One that the game keeps is written down once: two would each undo what the other writes.
local named: {[string]: Stat<any, any>}, written: {Stat<any, any>} = {}, {}

local function total(h: Held): any
  if type(h.base) == "boolean" then
    for _, c in ipairs(h.claims) do if c.value then return true end end
    return h.base
  end
  local sum, product = h.base, 1
  for _, c in ipairs(h.claims) do
    if c.times then product *= c.value else sum += c.value end
  end
  return sum * product
end

local function settle(o: any, s: Stat<any, any>, h: Held): ()
  local moved = false
  if s.read then -- what the game changed meanwhile, such as a new level's armor, stays
    local here = s.read(o)
    moved = here ~= h.seen
    if moved then h.base = if type(here) == "number" then h.base + here - h.seen else here end
    h.seen = here
  end
  local value, was, seen = total(h), h.wrote, h.seen
  if not s.write or not (moved or value ~= was) then return end
  h.wrote, h.seen = value, value
  local ok, problem = pcall(s.write, o, value)
  if not ok then h.wrote, h.seen = was, seen error(problem, 0) end
  -- a script may have changed it again as it was written, and that saw to the rest
  if s.read and h.wrote == value then h.seen = s.read(o) end
end

local function claim(o: any, s: Stat<any, any>, value: any, times: boolean): (any) -> ()
  if s.write then
    if not named[s.name] then named[s.name], written[#written + 1] = s, s end
    if named[s.name] ~= s then
      error(`two numbers are called {s.name}: write one, and require it`, 2)
    end
  end
  local kind = if times then "number" else type(s.base)
  local function check(new: any): ()
    if type(new) ~= kind then error(`{s.name} takes a {kind}, not {new}`, 3) end
  end
  check(value)
  local stats = held[o] or {}
  held[o] = stats
  local h = stats[s]
  if not h then
    local base = if s.read then s.read(o) else s.base
    h = { base = base, wrote = base, seen = base, claims = {} }
    stats[s] = h
  end
  local mine = { value = value, times = times }
  h.claims[#h.claims + 1] = mine
  atEnd(function()
    inner.forget(h.claims, mine)
    settle(o, s, h)
    if #h.claims == 0 then stats[s] = nil end
    if next(stats) == nil then held[o] = nil end
  end)
  settle(o, s, h)
  return function(now)
    if inner.alone then error(`{s.name}: only one computer would change it`, 2) end
    check(now)
    mine.value = now
    if stats[s] == h then settle(o, s, h) end
  end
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
  if not h then return if stat.read then stat.read(of) else stat.base end
  local value = total(h)
  if stat.read and type(value) == "number" then value += stat.read(of) :: any - h.seen end
  return value
end

---Looks at a thing again that the game has changed by itself: a unit that has turned into another
---type or is gone. It gets again what scripts give it, and nobody waits for what has happened.
function refresh(thing: any): ()
  inner.wake(thing)
  for _, s in ipairs(written) do
    local h = held[thing] and held[thing][s]
    if not h then continue end
    if s.write and not s.read then s.write(thing, s.base) end -- one that counts, as pauses do
    h.wrote = nil
    settle(thing, s, h)
  end
end
