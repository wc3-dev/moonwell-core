-- Object data of every kind.
return {
  guard = object.unit {
    id = "h000", from = "hfoo", name = "Gate Guard", hitPointsMaximumBase = 300,
    collisionSize = 40, acquisitionRange = 900,
  },
  key = object.item {
    id = "I000", from = "ratc", name = "Warden's Key", goldCost = 123, level = 7,
  },
  bark = object.ability {
    id = "A000", from = "AHad", name = "Bark", levels = 1, armorBonus_Had1 = 7, areaOfEffect = 300,
    buffs = "B000",
  },
  shield = object.ability {
    id = "A001", from = "AHds", name = "Short Shield", levels = 1, heroAbility = false,
    durationNormal = 1, durationHero = 1, manaCost = 0,
  },
  barkBuff = object.buff {
    id = "B000", from = "BHad", tooltip = "Bark", tooltipExtended = "Hard skin.",
  },
  steel = object.upgrade {
    id = "R000", from = "Rhme", levels = 2, name = { "Steel", "Good steel" },
  },
  crate = object.destructable { id = "B001", from = "LTlt", name = "Old Tree", hitPoints = 77 },
  stone = object.doodad { id = "D000", from = "LOrb", name = "Stone" },
  late = function() return object.unit { id = "h999", from = "hfoo" } end,
}
