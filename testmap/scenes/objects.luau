local skyfall, types, warden = require "skyfall", require "types", require "warden"

local function close(a: number, b: number): boolean return math.abs(a - b) < 0.05 end

scene("a unit of the map's own type plays its code", function()
  local log = types.log
  while #log > 0 do table.remove(log) end
  local u = spawn(types.guard, Player(0), at(600, -400))
  check("its code has begun", table.concat(log, " ") == "begins", table.concat(log, " "))
  wait(0.1)
  check("once", #log == 1, table.concat(log, " "))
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

scene("a unit that turns into another type has the code of that one", function()
  local log, tall = types.log, FourCC(types.tall.id)
  while #log > 0 do table.remove(log) end
  local u = spawn(types.low, Player(0), at(512, -1024))
  check("that of its own at first", close(BlzGetUnitArmor(u), 5), BlzGetUnitArmor(u))
  IssueImmediateOrderById(u, tall)
  wait(0.1)
  UnitSetUpgradeProgress(u, 99)
  local function turned(): boolean return GetUnitTypeId(u) == tall end
  race(function() waitUntil(turned) end, function() wait(5) end)
  wait(0.2)
  check("then the other", table.concat(log, " ") == "low no more tall", table.concat(log, " "))
  check("and nothing of the first", close(BlzGetUnitArmor(u), 7), BlzGetUnitArmor(u))
end)

scene("items, abilities, buffs, upgrades and trees", function()
  local thing = own(CreateItem(FourCC(types.key.id), 700, -400), RemoveItem)
  local what = `{GetItemName(thing)}, {GetItemLevel(thing)}`
  check("an item", what == "Warden's Key, 7", what)
  local boss = spawn(warden.type, Player(1), at(900, 1900))
  check("how far a boss sees foes", GetUnitAcquireRange(boss) == 900, GetUnitAcquireRange(boss))
  local u = spawn("hfoo", Player(0), at(800, -400))
  local was = BlzGetUnitArmor(u)
  teach(u, types.bark)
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
      teach(mage, types.call)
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

scene("an item plays its code for the unit that has it", function()
  local log = types.log
  local function said(what: string, now: string): ()
    local all = table.concat(log, " ")
    check(what, all == now, all)
    while #log > 0 do table.remove(log) end
  end
  local one, two = spawn("Hpal", Player(0), at(600, 600)), spawn("Hpal", Player(0), at(900, 600))
  local plain = BlzGetUnitArmor(one)
  local charm = own(CreateItem(FourCC(types.charm.id), 700, 700), RemoveItem)
  wait(0.1)
  said("nothing on the ground", "")
  UnitAddItem(one, charm)
  check("it gives what it has", close(BlzGetUnitArmor(one), plain + 4), BlzGetUnitArmor(one))
  UnitDropItemSlot(one, charm, 4)
  wait(0.2)
  said("one takes it, and moves it to another place", "Charm")
  UnitRemoveItem(one, charm)
  check("nothing is left of it", close(BlzGetUnitArmor(one), plain), BlzGetUnitArmor(one))
  said("one drops it", "ends")
  UnitAddItem(one, charm)
  UnitAddItem(two, charm)
  said("from hand to hand", "Charm ends Charm")
  KillUnit(two)
  wait(0.2)
  said("its owner dies", "ends")
  ReviveHero(two, 900, 600, false)
  wait(0.25)
  said("and comes back with it", "Charm")
  RemoveItem(charm)
  wait(0.2)
  said("it is removed", "ends")

  local potion = UnitAddItemById(one, FourCC(types.potion.id))
  SetWidgetLife(one, 50)
  wait(0.1)
  UnitUseItem(one, potion)
  wait(0.3)
  check("the potion is gone", GetItemTypeId(potion) == 0, GetItemTypeId(potion))
  said("a potion is drunk", "Potion ends")
  UnitAddItemById(one, FourCC(types.tome.id))
  wait(0.3)
  check("the tome is read", GetHeroLevel(one) == 2, GetHeroLevel(one))
  said("which is gone at once", "Tome ends")
end)

scene("an item casts a spell of the map's own", function()
  local hero, foe = spawn("Hpal", Player(0), at(0, 0)), spawn("hfoo", Player(1), at(500, 0))
  give(foe, paused, true)
  local scroll = UnitAddItemById(hero, FourCC(types.scroll.id))
  wait(0.1)
  UnitUseItemPoint(hero, scroll, 500, 0)
  local won = race(function() hurt(foe, hero):wait() end, function() wait(3) end)
  check("the spell plays", won == 1)
end)

scene("spells on a unit, on a point and on nothing, all on one hero", function()
  local hero, foe = spawn("Hpal", Player(0), at(0, 0)), spawn("hfoo", Player(1), at(300, 0))
  give(foe, paused, true)
  for _, s in { types.aim, types.shout, skyfall } do teach(hero, s) end
  wait(0.1)
  IssueTargetOrder(hero, types.aim.order, foe)
  wait(1)
  local c = types.casts[1].cast
  check("on the unit", c.target == foe and distance(c.point, foe) < 1, distance(c.point, foe))
  IssueImmediateOrder(hero, types.shout.order)
  wait(1)
  c = types.casts[2].cast
  local far = distance(c.point, types.casts[2].here)
  check("on nothing", c.caster == hero and far < 1, far)
  local ok, why = pcall(function() return c.target end)
  check("which has no target", not ok and tostring(why):find("no target") ~= nil, why)
  IssuePointOrder(hero, skyfall.order, -400, 0)
  wait(1.5)
  local missed = distance(hero, at(-400, 0))
  check("on a point", #types.casts == 2 and missed < 50, missed)
end)

scene("an error in the code of a type is told once", function()
  local u = spawn(types.broken, Player(0), at(0, 0))
  wait(1)
  local told = errors()
  check("once", #told == 1 and told[1]:find("in its code") ~= nil, #told)
  check("what it gave is gone", close(BlzGetUnitArmor(u), 2), BlzGetUnitArmor(u))
end)
