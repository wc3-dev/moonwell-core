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

local function play(u: unit, thing: any, t: any): ()
  local body = t and (t.lives or t.carried)
  if not body or living[thing] or IsUnitIllusion(u) then return end -- an image has the looks alone
  living[thing] = inner.start(t.name or t.id, function()
    atEnd(function()
      -- an error has ended it, the unit has lost the item, or the map is over
      if alive(u) or inner.world.over then return end
      living[thing] = nil
      inner.live(u)
    end)
    died(u):ends()
    if thing == u then body(u) else body(u, thing) end
  end, inner.world, true) -- what it gave stays until then
end

-- The units of the map, in the order in which they came, and the type that each had last.
local all: {unit}, was: {[unit]: number} = {}, {}

function inner.live(u: unit): ()
  if not was[u] then all[#all + 1], was[u] = u, GetUnitTypeId(u) end
  detach("a life", function() -- a dead hero comes back, and the game doesn't always say so
    waitUntil(function() return alive(u) or GetUnitTypeId(u) == 0 end)
    if GetUnitTypeId(u) == 0 then return end
    play(u, u, types["unit" .. GetUnitTypeId(u)])
    for slot = 0, UnitInventorySize(u) - 1 do
      local i = UnitItemInSlot(u, slot)
      if i then play(u, i, types["item" .. GetItemTypeId(i)]) end
    end
  end)
end

-- The game doesn't tell when a unit turns into another type, so all are looked at for it.
local function turns(): ()
  while true do
    wait(0.1)
    for i = #all, 1, -1 do
      local u, is = all[i], GetUnitTypeId(all[i])
      if is == was[u] then continue end
      was[u] = if is ~= 0 then is else nil
      if is == 0 then table.remove(all, i) continue end
      inner.safely("a unit that turned", function() inner.writeAgain(u) end)
      if living[u] then stop(living[u] :: Script) end
      living[u] = nil
      play(u, u, types["unit" .. is])
    end
  end
end

---- spells ----

local byId: {[string]: SpellData}, byCode: {[number]: SpellData} = {}, {}
local taught: {[number]: Stat<unit, boolean>} = {}

---A spell of the map's own: `cast` plays each time that a unit casts it.
function spell(s: SpellData): Spell
  local here = inner.spells[s.id] -- what the open map holds of it
  s.code, s.order = if here then FourCC(s.id) else nil, if here then here.order else nil
  inner.blank(s) -- the tool finds a place for one that is newer than the open map
  if s.code then byCode[s.code] = s end
  byId[s.id] = s
  return object("spell", s)
end

local function has(code: number): Stat<unit, boolean>
  taught[code] = taught[code] or {
    name = "ability " .. code, base = false,
    read = function(u) return GetUnitAbilityLevel(u, code) > 0 end,
    write = function(u, yes) inner.ability(u, code, yes) end,
  }
  return taught[code]
end

---Gives a unit a spell, or any ability by its type or code, for as long as the script lasts.
function teach(unit: unit, what: string | AbilityType | Spell, rank: number?): ()
  local id = if type(what) == "table" then what.id else what :: string
  local s = byId[id]
  local code = if s then s.code else FourCC(id)
  if code then give(unit, has(code), true) end
  if not code or GetUnitAbilityLevel(unit, code) == 0 then
    error(`the open map has no ability {id}`, 2)
  end
  if s then inner.fit(unit, s) end -- the tool gives it the numbers it has by now
  if rank then SetUnitAbilityLevel(unit, code, rank) end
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
  inner.hear(comes, "a unit comes", function() inner.live(GetTriggerUnit()) end)
  for _, u in ipairs(near(bounds, 0)) do inner.live(u) end -- those that are there already
  detach("turns", turns)
  local PICK, DROP = EVENT_PLAYER_UNIT_PICKUP_ITEM, EVENT_PLAYER_UNIT_DROP_ITEM
  inner.hear({ PICK, DROP }, "an item", function()
    local i = GetManipulatedItem()
    if living[i] then stop(living[i] :: Script) end
    living[i] = nil
    if GetTriggerEventId() ~= PICK then return end
    play(GetTriggerUnit(), i, types["item" .. GetItemTypeId(i)])
  end)
end
