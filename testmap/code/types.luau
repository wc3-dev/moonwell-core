-- Object data of every kind, for the scenes.
local skyfall = require "skyfall"
local types = { log = {} :: {string}, casts = {} :: {{ cast: Cast, here: Point }} }

types.guard = unitType {
  id = "h000", from = "hfoo", name = "Gate Guard", hitPointsMaximumBase = 300, collisionSize = 40,
  lives = function(u)
    give(u, armor, 4)
    atEnd(function() table.insert(types.log, "ends") end)
    table.insert(types.log, "begins")
  end,
}

types.key = itemType {
  id = "I000", from = "ratc", name = "Warden's Key", goldCost = 123, level = 7,
}
types.bark = abilityType {
  id = "A000", from = "AHad", name = "Bark", levels = 1, armorBonus_Had1 = 7, areaOfEffect = 300,
  buffs = "B000",
}
types.barkBuff = buffType {
  id = "B000", from = "BHad", tooltip = "Bark", tooltipExtended = "Hard skin.",
}
types.steel = upgradeType {
  id = "R000", from = "Rhme", levels = 2, name = { "Steel", "Good steel" },
}
types.crate = destructableType { id = "B001", from = "LTlt", name = "Old Tree", hitPoints = 77 }
types.stone = doodadType { id = "D000", from = "LOrb", name = "Stone" }

-- a unit that can come to life in every way that the game has
local function tougher(u: unit): () give(u, armor, 4) end
types.recruit = unitType {
  id = "h002", from = "hfoo", name = "Recruit", lives = tougher,
  buildTime = 1, goldCost = 0, lumberCost = 0, foodCost = 0,
}
types.camp = unitType { id = "h001", from = "hbar", name = "Camp", unitsTrained = "h002" }
types.call = abilityType {
  id = "A001", from = "AHwe", name = "Call", levels = 1, manaCost = 0, summonedUnitType = "h002",
}
types.captain = unitType { id = "H000", from = "Hpal", name = "Captain", lives = tougher }
types.broken = unitType {
  id = "h003", from = "hfoo", name = "Broken",
  lives = function(u)
    give(u, armor, 4)
    wait(0.1)
    error("in its code")
  end,
}

-- a tower that turns into another one, with code of its own
types.tall = unitType {
  id = "h005", from = "hgtw", name = "Tall Tower", defenseBase = 5, requirements = "",
  goldCost = 0, lumberCost = 0,
  lives = function(u)
    give(u, armor, 2)
    table.insert(types.log, "tall")
  end,
}
types.low = unitType {
  id = "h004", from = "hwtw", name = "Low Tower", defenseBase = 1, upgradesTo = types.tall.id,
  lives = function(u)
    give(u, armor, 4)
    atEnd(function() table.insert(types.log, "no more") end)
    table.insert(types.log, "low")
  end,
}

-- items: a charm, one that is used up, one that works as it is taken and one that casts a spell
local function charmed(u: unit, i: item): ()
  give(u, armor, 4)
  atEnd(function() table.insert(types.log, "ends") end)
  table.insert(types.log, GetItemName(i))
end
types.charm = itemType { id = "I001", from = "ratc", name = "Charm", carried = charmed }
types.potion = itemType { id = "I002", from = "phea", name = "Potion", carried = charmed }
types.tome = itemType { id = "I003", from = "tkno", name = "Tome", carried = charmed }
types.scroll = itemType {
  id = "I004", from = "phea", name = "Scroll", abilities = skyfall.id, carried = charmed,
}

-- spells on a unit and on nothing: skyfall is one on a point
local function casts(c: Cast): ()
  table.insert(types.casts, { cast = c, here = place(c.caster) })
end
types.aim = spell { id = "A101", name = "Aim", target = "unit", range = 600, cast = casts }
types.shout = spell { id = "A102", name = "Shout", target = "none", cast = casts }

return types
