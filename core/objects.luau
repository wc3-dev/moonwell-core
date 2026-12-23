-- Object data: one value holds the numbers, the texts and the code of a unit type, spell or item.

type Ranked = number | {number} -- one for all ranks, or one for each
export type Cast = { caster: unit, target: unit, point: Point, rank: number }
export type SpellData = {
  id: string, name: string, target: "none" | "point" | "unit", cast: (Cast) -> (),
  icon: string?, hotkey: string?, button: {number}?, tip: (string | {string})?,
  ranks: number?, range: Ranked?, area: Ranked?, mana: Ranked?, cooldown: Ranked?,
  fields: AbilityFields?, -- any other field of the ability, by its name in the World Editor
  code: number?, order: string?, -- set by the core: what the game knows the spell by
  [string]: never,
}

inner.objects = {} -- the tool writes the map's object data from it
local types: {[string]: any} = {} -- by the kind and the number of the id
local function object(kind: string, value: any): any
  inner.objects[#inner.objects + 1] = { kind = kind, value = value }
  if #value.id == 4 then types[kind .. FourCC(value.id)] = value end -- the tool tells of others
  return value
end

---A unit type. `lives` plays for each unit of it, for as long as the unit lives.
function unitType(t: UnitData): UnitType return object("unit", t) end

---An item type. `carried` plays for a unit and the item, for as long as the living unit has it.
function itemType(t: ItemData): ItemType return object("item", t) end

---An ability with no code of its own. One that has code is a `spell`.
function abilityType(t: AbilityData): AbilityType return object("ability", t) end

---A buff: the icon and text that show on a unit.
function buffType(t: BuffData): BuffType return object("buff", t) end

---An upgrade that a building researches.
function upgradeType(t: UpgradeData): UpgradeType return object("upgrade", t) end

---A tree, a gate or anything else that can be destroyed.
function destructableType(t: DestructableData): DestructableType
  return object("destructable", t)
end

---A doodad.
function doodadType(t: DoodadData): DoodadType return object("doodad", t) end

---- the code of a type plays for each unit of it, or that has the item, whoever made it ----

local living: {[any]: Script?} = {} -- by the unit or the item
local fallen: {unit} = {} -- a hero comes back, and the game doesn't always say so

local function play(u: unit, thing: any, t: any): ()
  local body = t and (t.lives or t.carried)
  if not body or living[thing] or IsUnitIllusion(u) then return end -- an image has the looks alone
  living[thing] = inner.start(t.name or t.id, function()
    atEnd(function()
      if alive(u) then return end -- an error has ended it, or the unit has lost the item
      living[thing] = nil
      fallen[#fallen + 1] = u
    end)
    died(u):ends()
    if thing == u then body(u) else body(u, thing) end
  end, inner.world, true) -- what it gave stays until then
end

local function live(u: unit): ()
  if not alive(u) then
    fallen[#fallen + 1] = u
    return
  end
  play(u, u, types["unit" .. GetUnitTypeId(u)])
  for slot = 0, UnitInventorySize(u) - 1 do
    local i = UnitItemInSlot(u, slot)
    if i then play(u, i, types["item" .. GetItemTypeId(i)]) end
  end
end

---- spells ----

local byCode: {[number]: SpellData}, taught: {[number]: Stat<unit, boolean>} = {}, {}

---A spell of the map's own: `cast` plays each time that a unit casts it.
function spell(s: SpellData): Spell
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

local NONE = { __index = function(_, name) error(`this cast has no {name}`, 2) end }
function inner.listen(): ()
  inner.hear(EVENT_PLAYER_UNIT_SPELL_EFFECT, "cast", function()
    local caster, code = GetTriggerUnit(), GetSpellAbilityId()
    local s = byCode[code]
    if not s then return end
    -- of a spell without one the game gives the caster, or an older target
    local target = if s.target == "unit" then GetSpellTargetUnit() else nil
    local aim = if s.target == "point" then at(GetSpellTargetX(), GetSpellTargetY()) else nil
    local c: Cast = setmetatable({
      caster = caster, target = target, rank = GetUnitAbilityLevel(caster, code),
      point = aim or place(target or caster),
    }, NONE) :: any
    detach(s.name, function()
      died(caster):ends()
      s.cast(c)
    end)
  end)

  local all, bounds = own(CreateRegion(), RemoveRegion), own(GetWorldBounds(), RemoveRect)
  RegionAddRect(all, bounds)
  local function comes(t: trigger) TriggerRegisterEnterRegion(t, all, nil) end
  inner.hear(comes, "a unit comes", function() live(GetTriggerUnit()) end)
  for _, u in ipairs(near(at(0, 0), 100000)) do live(u) end -- those that are there already
  local PICK, DROP = EVENT_PLAYER_UNIT_PICKUP_ITEM, EVENT_PLAYER_UNIT_DROP_ITEM
  inner.hear({ PICK, DROP }, "an item", function()
    local i = GetManipulatedItem()
    if living[i] then stop(living[i] :: Script) end
    living[i] = nil
    if GetTriggerEventId() ~= PICK then return end
    play(GetTriggerUnit(), i, types["item" .. GetItemTypeId(i)])
  end)

  detach("the fallen", function()
    while true do
      wait(0.1)
      for i = #fallen, 1, -1 do
        local u = fallen[i]
        if alive(u) or GetUnitTypeId(u) == 0 then
          table.remove(fallen, i)
          if alive(u) then live(u) end
        end
      end
    end
  end)
end
