local types, warden = require "types", require "warden"

local function close(a: number, b: number): boolean return math.abs(a - b) < 0.05 end

scene("a unit of the map's own type plays its code", function()
  local log = types.log
  while #log > 0 do table.remove(log) end
  local u = spawn(types.guard, Player(0), at(600, -400))
  wait(0.1)
  check("its code begins", table.concat(log, " ") == "begins", table.concat(log, " "))
  check("what it gave stays when it has returned", close(BlzGetUnitArmor(u), 6), BlzGetUnitArmor(u))
  local values = `{GetUnitName(u)}, {BlzGetUnitMaxHP(u)}, {BlzGetUnitCollisionSize(u)}`
  check("with its object data", values == "Gate Guard, 300, 40.0", values)
  KillUnit(u)
  wait(0.1)
  check("it ends as the unit dies", table.concat(log, " ") == "begins ends", table.concat(log, " "))
  run("a while", function()
    spawn(types.guard, Player(0), at(600, -400))
    wait(0.1)
  end)
  wait(0.2)
  check("or as it is taken away", #log == 4, table.concat(log, " "))
  local other = spawn(types.guard, Player(0), at(600, -400))
  wait(0.1)
  RemoveUnit(other)
  check("or as the map removes it", #log == 6, table.concat(log, " "))
end)

scene("items, abilities, buffs, upgrades and trees", function()
  local thing = own(CreateItem(FourCC(types.key.id), 700, -400), RemoveItem)
  local what = `{GetItemName(thing)}, {GetItemLevel(thing)}`
  check("an item", what == "Warden's Key, 7", what)
  local boss = spawn(warden.type, Player(1), at(900, 1900))
  check("how far a boss sees foes", GetUnitAcquireRange(boss) == 900, GetUnitAcquireRange(boss))
  local u = spawn("hfoo", Player(0), at(800, -400))
  local was = BlzGetUnitArmor(u)
  UnitAddAbility(u, FourCC(types.bark.id))
  wait(2.5)
  local has = BlzGetUnitArmor(u)
  check("a passive spell with a number of its own", close(has, was + 7), has)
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

scene("the code of a type, for every way that a unit of it comes to life", function()
  local function tougher(u: unit?, base: number, what: string): ()
    local has = if u then BlzGetUnitArmor(u) else -1
    check(what, close(has, base + 4), has)
  end
  local made: {[string]: unit} = {}
  local plain = BlzGetUnitArmor(spawn("Hpal", Player(0), at(-1500, 900)))
  local camp = spawn(types.camp, Player(0), at(-1200, -600))
  local mage = spawn("Hamg", Player(0), at(-600, -1000))
  local bounds, everywhere = own(GetWorldBounds(), RemoveRect), own(CreateRegion(), RemoveRegion)
  RegionAddRect(everywhere, bounds)
  local comes = event("comes", function(t) TriggerRegisterEnterRegion(t, everywhere, nil) end,
    function() return GetTriggerUnit() end)
  comes():on(function(u)
    if GetUnitTypeId(u) ~= FourCC("h002") or u == made.asked then return end
    own(u, RemoveUnit)
    if IsUnitIllusion(u) then
      made.image = u
    elseif distance(u, camp) < distance(u, mage) then
      made.trained = u
    else
      made.summoned = u
    end
    wait(99)
  end)
  local function within(seconds: number, holds: () -> any): ()
    race(function() waitUntil(holds) end, function() wait(seconds) end)
    wait(0.15)
  end
  local parts: {() -> ()} = {
    function()
      check("the camp takes the order", IssueImmediateOrderById(camp, FourCC("h002")))
      within(5, function() return made.trained end)
      tougher(made.trained, 2, "trained")
    end,
    function()
      UnitAddAbility(mage, FourCC("A001"))
      SetUnitState(mage, UNIT_STATE_MANA, 200)
      wait(0.1)
      check("the mage takes the order", IssueImmediateOrder(mage, "waterelemental"))
      within(4, function() return made.summoned end)
      tougher(made.summoned, 2, "summoned")
    end,
    function()
      local hero = spawn(types.captain, Player(0), at(900, 900))
      wait(0.1)
      tougher(hero, plain, "a hero")
      KillUnit(hero)
      wait(3)
      local dead = BlzGetUnitArmor(hero)
      check("nothing is left while he is dead", close(dead, plain), dead)
      ReviveHero(hero, 900, 900, false)
      wait(0.25)
      tougher(hero, plain, "revived")
    end,
    function()
      local hero = spawn(types.captain, Player(0), at(1300, 900))
      UnitAddItemById(hero, FourCC("ankh"))
      wait(0.1)
      KillUnit(hero)
      wait(1)
      within(8, function() return alive(hero) end)
      tougher(hero, plain, "back by an Ankh")
    end,
    function()
      local hero = spawn("Hpal", Player(0), at(900, 300))
      local asked = spawn(types.recruit, Player(0), at(1000, 300))
      made.asked = asked
      local wand = UnitAddItemById(hero, FourCC("will"))
      wait(0.1)
      UnitUseItemTarget(hero, wand, asked)
      within(4, function() return made.image end)
      local image = made.image
      check("there is an image of him", image ~= nil and IsUnitIllusion(image))
      local has = if image then BlzGetUnitArmor(image) else -1
      check("with his looks and not his code", close(has, 2), has)
    end,
  }
  local going = #parts
  for i, body in parts do
    run("way " .. i, function()
      atEnd(function() going -= 1 end)
      body()
    end)
  end
  waitUntil(function() return going == 0 end)
end)
