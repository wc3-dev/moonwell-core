-- Object data: one value holds the numbers, the texts and the code of a unit type, spell or item.

type Ranked = number | {number} -- one for all ranks, or one for each
export type Cast = { caster: unit, target: unit?, point: Point, rank: number }
export type Spell = {
  id: string, name: string, target: "none" | "point" | "unit", cast: (Cast) -> (),
  icon: string?, hotkey: string?, button: {number}?, tip: (string | {string})?,
  ranks: number?, range: Ranked?, area: Ranked?, mana: Ranked?, cooldown: Ranked?,
  fields: AbilityFields?, -- any other field of the ability, by its name in the World Editor
  code: number?, order: string?, -- set by the core: what the game knows the spell by
}

inner.objects = {} -- the tool writes the map's object data from it
local function object(kind: string, value: any): any
  inner.objects[#inner.objects + 1] = { kind = kind, value = value }
  return value
end

local types: {[number]: UnitType} = {}
---A unit type. `lives` plays for each unit of it, for as long as the unit lives.
function unitType(t: UnitType): UnitType
  types[FourCC(t.id)] = t
  return object("unit", t)
end

---An item type.
function itemType(t: ItemType): ItemType return object("item", t) end

---An ability with no code of its own. One that has code is a `spell`.
function abilityType(t: AbilityType): AbilityType return object("ability", t) end

---A buff: the icon and text that show on a unit.
function buffType(t: BuffType): BuffType return object("buff", t) end

---An upgrade that a building researches.
function upgradeType(t: UpgradeType): UpgradeType return object("upgrade", t) end

---A tree, a gate or anything else that can be destroyed.
function destructableType(t: DestructableType): DestructableType
  return object("destructable", t)
end

---A doodad.
function doodadType(t: DoodadType): DoodadType return object("doodad", t) end

---- the code of a unit type plays for each unit of it, whoever made the unit ----

local living: {[unit]: Script?} = {}
local fallen: {unit} = {} -- a hero comes back, and the game doesn't always say so

local function live(u: unit): ()
  local t = types[GetUnitTypeId(u)]
  local lives = t and t.lives
  if not lives or living[u] or IsUnitIllusion(u) then return end -- an image has the looks alone
  if not alive(u) then
    fallen[#fallen + 1] = u
    return
  end
  living[u] = inner.start(t.name or t.id, function()
    atEnd(function()
      living[u] = nil
      fallen[#fallen + 1] = u
    end)
    died(u):ends()
    lives(u)
  end, inner.world, true) -- what it gave stays until the unit dies
end

---Removes a unit, and with it its script and all that scripts gave it.
function inner.remove(u: unit): ()
  local script = living[u]
  if script then stop(script) end
  inner.forgetNumbers(u)
  RemoveUnit(u)
end

---- spells ----

local byCode: {[number]: Spell}, taught: {[number]: Stat<unit, boolean>} = {}, {}

---A spell of the map's own: `cast` plays each time that a unit casts it.
function spell(s: Spell): Spell
  local here = inner.spells[s.id] -- what the open map holds of it
  s.code, s.order = if here then FourCC(s.id) else nil, if here then here.order else nil
  inner.blank(s) -- the tool finds a place for one that is newer than the open map
  if s.code then byCode[s.code] = s end
  return object("spell", s)
end

local function has(code: number): Stat<unit, boolean>
  taught[code] = taught[code] or {
    name = "a spell", base = false,
    read = function(u) return GetUnitAbilityLevel(u, code) > 0 end,
    write = function(u, yes)
      if yes then UnitAddAbility(u, code) else UnitRemoveAbility(u, code) end
    end,
  }
  return taught[code]
end

---Gives a unit a spell for as long as the running script lasts.
function teach(unit: unit, spell: Spell, rank: number?): ()
  local code = spell.code or error(`{spell.name} is not in the open map: open it again`, 2)
  give(unit, has(code), true)
  inner.fit(unit, spell) -- the tool gives it the numbers it has by now
  if rank then SetUnitAbilityLevel(unit, code, rank) end
end

---Orders a unit to cast a spell it has. Gives false if the game refuses the order.
function cast(unit: unit, spell: Spell, where: Where?): boolean
  local order = spell.order or ""
  if not where then return IssueImmediateOrder(unit, order) end
  if type(where) ~= "table" then return IssueTargetOrder(unit, order, where :: unit) end
  local p = where :: Point
  return IssuePointOrder(unit, order, p.x, p.y)
end

---- what the core listens to, from the moment that the map's files are loaded ----

function inner.listen(): ()
  inner.hear(EVENT_PLAYER_UNIT_SPELL_EFFECT, "cast", function()
    local caster, code, target = GetTriggerUnit(), GetSpellAbilityId(), GetSpellTargetUnit()
    local s = byCode[code]
    if not s then return end
    local c: Cast = {
      caster = caster, target = target, rank = GetUnitAbilityLevel(caster, code),
      point = if target then place(target) else { x = GetSpellTargetX(), y = GetSpellTargetY() },
    }
    detach(s.name, function()
      died(caster):ends()
      s.cast(c)
    end)
  end)

  local everywhere, bounds, there = CreateRegion(), GetWorldBounds(), CreateGroup()
  RegionAddRect(everywhere, bounds)
  own(everywhere, RemoveRegion)
  local function comes(t: trigger) TriggerRegisterEnterRegion(t, everywhere, nil) end
  inner.hear(comes, "a unit comes", function() live(GetTriggerUnit()) end)
  GroupEnumUnitsInRect(there, bounds, nil)
  for i = 0, BlzGroupGetSize(there) - 1 do live(BlzGroupUnitAt(there, i)) end
  DestroyGroup(there)
  RemoveRect(bounds)

  detach("the fallen", function()
    while true do
      wait(0.1)
      for i = #fallen, 1, -1 do
        local u = fallen[i]
        if alive(u) or GetUnitTypeId(u) == 0 then
          table.remove(fallen, i)
          live(u)
        end
      end
    end
  end)
end
