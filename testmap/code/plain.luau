-- What the scenes need of units, by the game's own functions.
local plain = {}

---Makes a unit that is there for as long as the running script lasts.
function plain.unit(id: string, owner: player, x: number, y: number): unit
  return own(CreateUnit(owner, FourCC(id), x, y, 270), RemoveUnit)
end

function plain.lives(u: unit): boolean
  return GetUnitTypeId(u) ~= 0 and GetWidgetLife(u) > 0.405
end

---A unit dies.
plain.dies = event("dies", EVENT_PLAYER_UNIT_DEATH, function()
  local unit, killer = GetTriggerUnit(), GetKillingUnit()
  return { unit = unit, killer = killer }, unit, killer
end)

---Armor, with what the game itself adds.
plain.armor = {
  name = "armor", base = 0, read = BlzGetUnitArmor, write = BlzSetUnitArmor,
} :: Stat<unit, number>

return plain
