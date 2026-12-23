-- Spells while a map is made. The open map has blank spells: one that is newer than the map takes a
-- blank with the same kind of target, and every spell gets its numbers when a unit is taught it.
local mw = ...

---Finds what the open map has for a spell: its own ability if that fits, or a blank.
function mw.blank(s: any): ()
  local own = mw.spells[s.id]
  local function fits(here: any): boolean
    return here ~= nil and here.target == s.target and here.ranks >= (s.ranks or 1)
  end
  if fits(own) then return end
  s.code, s.order = nil, nil
  for i = 0, 9 do
    local id = `M{s.target:sub(1, 1)}0{i}`
    if fits(mw.spells[id]) and not mw.taken[id] then
      mw.taken[id] = true
      s.code, s.order = FourCC(id), mw.spells[id].order
      return
    end
  end
end

local function of(value: any, rank: number): any
  if type(value) == "table" then return value[math.min(rank, #value)] end
  return value
end

---Gives a unit's spell the numbers and texts that the code has now.
function mw.fit(u: unit, s: any): ()
  local code, a = s.code, BlzGetUnitAbility(u, s.code)
  for id, other: any in next, mw.spells do
    local another = other.order == s.order and FourCC(id) ~= code
    if another and GetUnitAbilityLevel(u, FourCC(id)) > 0 then
      error(`{s.name} and {id} have one order, so no unit can have both: change an id`, 3)
    end
  end
  if s.icon then BlzSetAbilityIcon(code, mw.icon(s.icon)) end
  if s.button then
    BlzSetAbilityPosX(code, s.button[1])
    BlzSetAbilityPosY(code, s.button[2])
  end
  for rank = 1, s.ranks or 1 do
    BlzSetAbilityTooltip(code, s.name, rank - 1)
    BlzSetAbilityExtendedTooltip(code, of(s.tip, rank) or " ", rank - 1)
    BlzSetAbilityRealLevelField(a, ABILITY_RLF_CAST_RANGE, rank - 1, of(s.range, rank) or 700)
    BlzSetAbilityRealLevelField(a, ABILITY_RLF_AREA_OF_EFFECT, rank - 1, of(s.area, rank) or 0)
    BlzSetUnitAbilityCooldown(u, code, rank - 1, of(s.cooldown, rank) or 0)
    BlzSetUnitAbilityManaCost(u, code, rank - 1, of(s.mana, rank) or 0)
  end
end

---The path of an icon that is given by its name alone.
function mw.icon(name: string): string
  return if name:find("[\\/.]") then name else `ReplaceableTextures\\CommandButtons\\{name}.blp`
end
