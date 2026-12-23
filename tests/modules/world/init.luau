-- A module for the tests: what a map finds in one, with types of every kind.
local World = {}

export type Point = { x: number, y: number }
export type Where = Point | widget | rect
export type Death = { unit: unit, killer: unit? }
export type Wound = { target: unit, source: unit?, attack: boolean, amount: number }
export type Hit = {
  target: unit, source: unit?, attack: boolean, amount: number, plus: number, times: number,
}
export type Cast = { caster: unit, target: unit, point: Point, rank: number }
export type SpellData = {
  id: string, name: string, target: "none" | "point" | "unit", cast: (Cast) -> (),
  range: (number | {number})?, area: (number | {number})?, cooldown: number?, [string]: never,
}
export type Spell = { id: string, name: string, range: any, area: any }
type OfUnit<T> = (unit: unit?, by: unit?) -> Happening<T>

World.died = event("died", EVENT_PLAYER_UNIT_DEATH, function()
  return { unit = GetTriggerUnit(), killer = GetKillingUnit() } :: Death, GetTriggerUnit()
end) :: OfUnit<Death>
World.hit = event("hit") :: OfUnit<Hit>
World.hurt = event("hurt") :: OfUnit<Wound>

World.armor = { name = "armor", base = 0, read = BlzGetUnitArmor } :: Stat<unit, number>
World.speed = { name = "speed", base = 0, write = SetUnitMoveSpeed } :: Stat<unit, number>
World.paused = { name = "paused", base = false, write = BlzPauseUnitEx } :: Stat<unit, boolean>

function World.at(x: number, y: number): Point return { x = x, y = y } end

function World.of(where: Where): Point
  if type(where) == "table" then return where end
  return World.at(GetWidgetX(where :: any), GetWidgetY(where :: any))
end

function World.distance(a: Where, b: Where): number
  local p, q = World.of(a), World.of(b)
  return math.sqrt((p.x - q.x) ^ 2 + (p.y - q.y) ^ 2)
end

function World.alive(unit: unit): boolean return GetWidgetLife(unit) > 0.405 end

function World.near(where: Where, radius: number, which: ((unit) -> boolean)?): {unit}
  local u = GetTriggerUnit()
  return if World.distance(u, where) < radius and (not which or which(u)) then { u } else {}
end

---Makes a unit that is there for as long as the running script lasts.
function World.spawn(what: string | UnitType, owner: player, where: Where, facing: number?): unit
  local id, p = if type(what) == "table" then what.id else what :: string, World.of(where)
  return own(CreateUnit(owner, FourCC(id), p.x, p.y, facing or 270), RemoveUnit)
end

function World.effect(model: string, where: Where, attach: string?): effect
  return own(AddSpecialEffectTarget(model, where :: any, attach or "origin"), DestroyEffect)
end

---Gives a spell its ability.
function World.spell(s: SpellData): Spell
  object.ability({ id = s.id, from = "ANcl", tooltipNormal = { s.name } }, {})
  return s :: any
end

function World.teach(unit: unit, what: string | AbilityType | Spell, rank: number?): ()
  UnitAddAbility(unit, FourCC(if type(what) == "table" then (what :: any).id else what :: string))
  if rank then SetUnitAbilityLevel(unit, FourCC("AHbz"), rank) end
end

return World
