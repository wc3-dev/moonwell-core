-- Object data: values in the code that become the World Editor's.
local plain, types = require "plain", require "types"

scene("units, items, abilities, buffs, upgrades and trees", function()
  local u = plain.unit(types.guard.id, Player(0), 800, -400)
  local values = `{GetUnitName(u)}, {BlzGetUnitMaxHP(u)}, {BlzGetUnitCollisionSize(u)}`
  check("a unit", values == "Gate Guard, 300, 40.0", values)
  check("how far he sees foes", GetUnitAcquireRange(u) == 900, GetUnitAcquireRange(u))
  local thing = own(CreateItem(FourCC(types.key.id), 700, -400), RemoveItem)
  local what = `{GetItemName(thing)}, {GetItemLevel(thing)}`
  check("an item", what == "Warden's Key, 7", what)
  local was = BlzGetUnitArmor(u)
  UnitAddAbility(u, FourCC(types.bark.id))
  wait(2.5)
  local has = BlzGetUnitArmor(u)
  check("an ability with a number of its own", math.abs(has - was - 7) < 0.05, has)
  check("its buff", GetUnitAbilityLevel(u, FourCC(types.barkBuff.id)) == 1)
  local steel = FourCC(types.steel.id)
  local levels = GetPlayerTechMaxAllowed(Player(0), steel)
  check("an upgrade", levels == 2, levels)
  check("the names of its levels", GetObjectName(steel) == "Steel", GetObjectName(steel))
  local crate = CreateDestructable(FourCC(types.crate.id), 500, 500, 0, 1, 0)
  local tree = own(crate, RemoveDestructable)
  what = `{GetDestructableName(tree)}, {GetDestructableMaxLife(tree)}`
  check("a tree", what == "Old Tree, 77.0", what)
end)

scene("object data is made before the map plays", function()
  check("what the open map holds", object.open("h000") ~= nil and object.open("h999") == nil)
  check("this map is not finished", finished == false, finished)
  local late = types.late
  local ok, why = pcall(late)
  check("later it is refused", not ok and tostring(why):find("before it plays") ~= nil, why)
end)
