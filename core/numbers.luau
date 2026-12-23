-- Numbers that change: what scripts give and multiply adds up, and goes back in any order.

---A number, or something on or off, of a unit, a player or anything else.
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
  if s.write then
    if not named[s.name] then named[s.name], written[#written + 1] = s, s end
    if named[s.name] ~= s then
      error(`two numbers are called {s.name}: write one, and require it`, 2)
    end
  end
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

---Writes a unit's numbers again, once it has turned into another type: the game drops some then.
function inner.writeAgain(u: unit): ()
  for _, s in ipairs(written) do
    local h = held[u] and held[u][s]
    if not h then continue end
    if s.write and not s.read then s.write(u, s.base) end -- the game counts pauses
    h.wrote = nil
    settle(u, s, h)
  end
end

---- the game's own, made the way a map makes its own ----

---Armor, with what the game itself adds.
armor = {
  name = "armor", base = 0, read = BlzGetUnitArmor, write = BlzSetUnitArmor,
} :: Stat<unit, number>

-- One that is not permanent goes as soon as the unit turns into another type.
function inner.ability(u: unit, code: number, yes: boolean): ()
  if yes then UnitAddAbility(u, code) else UnitRemoveAbility(u, code) end
  UnitMakeAbilityPermanent(u, yes, code)
end

-- Damage and the pace of attacks sit in abilities, as those of the game's items do. No unit and no
-- item of the game's has these two.
local function bonus(u: unit, id: string, by: number, set: (ability) -> ...any): ()
  local code = FourCC(id)
  inner.ability(u, code, by ~= 0)
  if by ~= 0 then set(BlzGetUnitAbility(u, code)) end
end

---What a unit's attacks deal, without the dice. What scripts add shows as that of an item.
damage = {
  name = "damage", base = 0,
  read = function(u) return BlzGetUnitBaseDamage(u, 0) end,
  write = function(u, value: number)
    local by = math.floor(value - BlzGetUnitBaseDamage(u, 0) + 0.5)
    bonus(u, "ADN5", by, function(a)
      BlzSetAbilityIntegerLevelField(a, ABILITY_ILF_ATTACK_BONUS, 0, by)
    end)
  end,
} :: Stat<unit, number>

---How fast a unit walks.
speed = {
  name = "speed", base = 0, read = GetUnitDefaultMoveSpeed, write = SetUnitMoveSpeed,
} :: Stat<unit, number>

---How fast a unit attacks: 1 is its usual pace, and 1.5 half as fast again.
---Agility and items add to it, and the game keeps it between 0.2 and 5.
attackSpeed = {
  name = "attack speed", base = 1,
  write = function(u, value: number)
    bonus(u, "AASw", value - 1, function(a)
      BlzSetAbilityRealLevelField(a, ABILITY_RLF_ATTACK_SPEED_INCREASE_ISX1, 0, value - 1)
    end)
  end,
} :: Stat<unit, number>

---A paused unit does nothing.
paused = { name = "paused", base = false, write = BlzPauseUnitEx } :: Stat<unit, boolean>

---An invulnerable unit can't be hurt or aimed at.
invulnerable = {
  name = "invulnerable", base = false, read = BlzIsUnitInvulnerable, write = SetUnitInvulnerable,
} :: Stat<unit, boolean>

---A hidden unit is not seen, and nothing finds it.
hidden = {
  name = "hidden", base = false, read = IsUnitHidden,
  write = function(u, yes) ShowUnit(u, not yes) end,
} :: Stat<unit, boolean>
