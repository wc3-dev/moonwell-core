-- Numbers that change: what scripts give and multiply adds up, and goes back in any order.

---A number, or something on or off, of a unit, a player or anything else.
---With `read` and `write` it is one that the game keeps.
export type Stat<O, T> = {
  name: string, base: T, read: ((O) -> T)?, write: ((O, T) -> ...any)?, [string]: never,
}
type Claim = { value: any, times: boolean }
-- `base` is the game's own part, `wrote` what was written last, `seen` what it then read as
type Held = { base: any, wrote: any, seen: any, claims: {Claim} }
local held: {[any]: {[any]: Held}} = {}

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
    if type(here) == "number" then
      if math.abs(here - h.seen) > 0.05 then moved, h.base = true, h.base + here - h.seen end
    elseif here ~= h.seen then
      moved, h.base = true, here
    end
  end
  local value = total(h)
  if s.write and (moved or value ~= h.wrote) then
    s.write(o, value)
    h.wrote = value
  end
  if s.read then h.seen = s.read(o) end
end

local function claim(o: any, s: Stat<any, any>, value: any, times: boolean): (any) -> ()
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
  settle(o, s, h)
  atEnd(function()
    inner.forget(h.claims, mine)
    if held[o] ~= stats then return end -- the unit is gone
    settle(o, s, h)
    if #h.claims == 0 then stats[s] = nil end
    if next(stats) == nil then held[o] = nil end
  end)
  return function(now)
    mine.value = now
    if held[o] == stats and stats[s] == h then settle(o, s, h) end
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

function inner.forgetNumbers(of: any): () held[of] = nil end

---- the game's own, made the way a map makes its own ----

---Armor, with what the game itself adds.
armor = {
  name = "armor", base = 0, read = BlzGetUnitArmor, write = BlzSetUnitArmor,
} :: Stat<unit, number>

---The base damage of a unit's first attack.
damage = {
  name = "damage", base = 0,
  read = function(u) return BlzGetUnitBaseDamage(u, 0) end,
  write = function(u, value) BlzSetUnitBaseDamage(u, math.floor(value), 0) end,
} :: Stat<unit, number>

---How fast a unit walks.
speed = {
  name = "speed", base = 0, read = GetUnitDefaultMoveSpeed, write = SetUnitMoveSpeed,
} :: Stat<unit, number>

---How large a unit is drawn: 1 is its usual size.
size = {
  name = "size", base = 1,
  write = function(u, value: number) -- a type's own scale differs between the graphics
    local scale = value * BlzGetUnitRealField(u, UNIT_RF_SCALING_VALUE)
    SetUnitScale(u, scale, scale, scale)
  end,
} :: Stat<unit, number>

---How high above the ground a unit is.
height = {
  name = "height", base = 0, read = GetUnitFlyHeight,
  write = function(u, value)
    local crow = FourCC("Amrf") -- lets a unit that walks leave the ground
    if UnitAddAbility(u, crow) then UnitRemoveAbility(u, crow) end
    SetUnitFlyHeight(u, value, 0)
  end,
} :: Stat<unit, number>

---A paused unit does nothing.
paused = { name = "paused", base = false, write = BlzPauseUnitEx } :: Stat<unit, boolean>

---An invulnerable unit can't be hurt or aimed at.
invulnerable = {
  name = "invulnerable", base = false, read = BlzIsUnitInvulnerable, write = SetUnitInvulnerable,
} :: Stat<unit, boolean>
