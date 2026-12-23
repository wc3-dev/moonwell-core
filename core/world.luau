-- The world: places, the units there, and what a script puts in it.

export type Point = { x: number, y: number }
export type Where = Point | unit

---A point.
function at(x: number, y: number): Point return { x = x, y = y } end

---The point where a unit is. Of a point it gives the point itself.
function place(where: Where): Point
  if type(where) == "table" then return where :: Point end
  return { x = GetUnitX(where :: unit), y = GetUnitY(where :: unit) }
end

---The point at a distance and in a direction: 0 is to the right, 90 up.
function around(where: Where, distance: number, degrees: number): Point
  local p, angle = place(where), math.rad(degrees)
  return { x = p.x + distance * math.cos(angle), y = p.y + distance * math.sin(angle) }
end

---How far apart two are.
function distance(a: Where, b: Where): number
  local p, q = place(a), place(b)
  return math.sqrt((q.x - p.x) ^ 2 + (q.y - p.y) ^ 2)
end

-- The units that were removed in this moment. The game still has them until its next one.
local removed: {[unit]: boolean}, moment = {}, 0

---Whether a unit lives. False for one that has been removed.
function alive(unit: unit): boolean
  if removed[unit] and moment == now() then return false end
  return GetUnitTypeId(unit) ~= 0 and GetWidgetLife(unit) > 0.405
end

---Removes a unit, and with it its script and all that scripts gave it.
function inner.remove(u: unit): ()
  if moment ~= now() then removed, moment = {}, now() end
  removed[u] = true
  inner.forgetNumbers(u)
  inner.removed(u)
  RemoveUnit(u)
end

local group = own(CreateGroup(), DestroyGroup) -- made at the start, so that views can use it

---The living units within a radius, or only those that `which` holds for.
function near(where: Where, radius: number, which: ((unit) -> boolean)?): {unit}
  local p, there, found = place(where), {} :: {unit}, {} :: {unit}
  GroupEnumUnitsInRange(group, p.x, p.y, radius, nil)
  for i = 0, BlzGroupGetSize(group) - 1 do there[i + 1] = BlzGroupUnitAt(group, i) end
  for _, u in ipairs(there) do
    if alive(u) and (not which or which(u)) then found[#found + 1] = u end
  end
  return found
end

---Makes a unit that is there for as long as the running script lasts.
function spawn(what: string | UnitType, owner: player, where: Where, facing: number?): unit
  local id, p = if type(what) == "table" then what.id else what :: string, place(where)
  local u = CreateUnit(owner, FourCC(id), p.x, p.y, facing or 270)
  return own(u or error(`the open map has no unit type {id}`, 2), inner.remove)
end

---Shows a model at a point, or on a unit, for as long as the running script lasts.
function effect(model: string, where: Where, attach: string?): effect
  local p = place(where)
  return own(if type(where) == "table" then AddSpecialEffect(model, p.x, p.y)
    else AddSpecialEffectTarget(model, where :: unit, attach or "origin"), DestroyEffect)
end

---Moves a unit in a line, or in an arc of that height, and waits until it is there.
---Two moves at once add up.
function glide(unit: unit, to: Where, seconds: number, arc: number?): ()
  race(function() -- a script of its own, so that the height it gives goes with it
    local steps, goal = math.max(1, math.floor(seconds / 0.02 + 0.5)), place(to)
    local dx, dy = (goal.x - GetUnitX(unit)) / steps, (goal.y - GetUnitY(unit)) / steps
    local lift = if arc then give(unit, height, 0) else nil
    for i = 1, steps do
      wait(0.02)
      SetUnitX(unit, GetUnitX(unit) + dx)
      SetUnitY(unit, GetUnitY(unit) + dy)
      if arc and lift then lift(4 * i / steps * (1 - i / steps) * arc) end
    end
  end)
end
