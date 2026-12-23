-- Places: points, who is near them, and what a script puts there.

export type Point = { x: number, y: number }
---Where something is or goes: a point, a unit or item, or a region of the World Editor's.
export type Where = Point | widget | rect

local function region(where: Where): boolean
  return type(where) ~= "table" and tostring(where):sub(1, 5) == "rect:"
end

-- The middle, and half the width and height, which only a region has.
local function box(where: any): (number, number, number, number)
  if type(where) == "table" then return where.x, where.y, 0, 0 end
  if not region(where) then return GetWidgetX(where), GetWidgetY(where), 0, 0 end
  local x, y = GetRectCenterX(where), GetRectCenterY(where)
  return x, y, GetRectMaxX(where) - x, GetRectMaxY(where) - y
end

---A point.
function at(x: number, y: number): Point return { x = x, y = y } end

---The point where something is, or the middle of a region. Of a point it gives the point itself.
function place(where: Where): Point
  if type(where) == "table" then return where :: Point end
  local x, y = box(where)
  return { x = x, y = y }
end

---How far apart two are. A region is as far as its nearest edge, and not away from what is in it.
function distance(a: Where, b: Where): number
  local ax, ay, aw, ah = box(a)
  local bx, by, bw, bh = box(b)
  local x, y = math.abs(ax - bx) - aw - bw, math.abs(ay - by) - ah - bh
  return math.sqrt(math.max(0, x) ^ 2 + math.max(0, y) ^ 2)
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

local group = own(CreateGroup(), DestroyGroup)

---The living units within a radius, or only those that `which` holds for. In a region: radius 0.
function near(where: Where, radius: number, which: ((unit) -> boolean)?): {unit}
  local there, found = {} :: {unit}, {} :: {unit}
  local x, y, wide, high = box(where)
  GroupEnumUnitsInRange(group, x, y, radius + math.sqrt(wide ^ 2 + high ^ 2), nil)
  for i = 0, BlzGroupGetSize(group) - 1 do there[i + 1] = BlzGroupUnitAt(group, i) end
  for _, u in ipairs(there) do
    local inside = wide + high == 0 or distance(u, where) <= radius
    if inside and alive(u) and (not which or which(u)) then found[#found + 1] = u end
  end
  return found
end

---Makes a unit that is there for as long as the running script lasts.
function spawn(what: string | UnitType, owner: player, where: Where, facing: number?): unit
  local id, p = if type(what) == "table" then what.id else what :: string, place(where)
  local u = CreateUnit(owner, FourCC(id), p.x, p.y, facing or 270)
  own(u or error(`the open map has no unit type {id}`, 2), inner.remove)
  inner.live(u) -- its type's code begins now: the game tells of it only when this script waits
  return u
end

---Shows a model at a place, or on a unit or item, for as long as the running script lasts.
function effect(model: string, where: Where, attach: string?): effect
  local p = place(where)
  local on = type(where) ~= "table" and not region(where)
  return own(if on then AddSpecialEffectTarget(model, where :: widget, attach or "origin")
    else AddSpecialEffect(model, p.x, p.y), DestroyEffect)
end
