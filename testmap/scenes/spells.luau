local skyfall, more = require "skyfall", require "more"

local function close(a: number, b: number, by: number?): boolean
  return math.abs(a - b) <= (by or 1)
end

scene("skyfall leaps, hurts and dazes", function()
  local hero, grunts = spawn("Hpal", Player(0), at(0, 0), 0), {} :: {unit}
  teach(hero, skyfall)
  for i, y in { -90, 0, 90 } do
    grunts[i] = spawn("ogru", Player(1), at(640, y), 180)
    give(grunts[i], paused, true)
  end
  local life, walks, highest = GetWidgetLife(grunts[1]), GetUnitMoveSpeed(grunts[1]), 0
  wait(0.1)
  check("the hero takes the order", IssuePointOrder(hero, skyfall.order, 500, 0))
  race(function() hit(grunts[1]):wait() end, function()
    while true do
      highest = math.max(highest, GetUnitFlyHeight(hero))
      wait(0.02)
    end
  end, function() wait(3) end)
  wait(0.02)
  check("he leaps", highest > 100, highest)
  check("he lands at the point", close(GetUnitX(hero), 500, 5), GetUnitX(hero))
  for _, g in grunts do check("each is hurt", GetWidgetLife(g) < life - 100, GetWidgetLife(g)) end
  local slow = GetUnitMoveSpeed(grunts[1])
  check("they are slowed", close(slow, math.max(150, walks / 2)), slow)
  wait(1.1)
  check("and quick again after a second", close(GetUnitMoveSpeed(grunts[1]), walks))
  check("the hero stands free on the ground",
    not get(hero, paused) and close(GetUnitFlyHeight(hero), 0), GetUnitFlyHeight(hero))
end)

scene("a caster killed in the air leaves nothing behind", function()
  local hero = spawn("Hpal", Player(0), at(0, 0), 0)
  teach(hero, skyfall)
  wait(0.1)
  IssuePointOrder(hero, skyfall.order, 600, 0)
  waitUntil(function() return GetUnitFlyHeight(hero) > 50 end, 0.02)
  KillUnit(hero)
  local up = GetUnitFlyHeight(hero)
  check("he is put back on the ground at once", close(up, 0), up)
end)

scene("a spell with three ranks", function()
  local lost, mana, cool, tips = {}, {}, {}, {} :: {string}
  for rank = 1, 3 do
    local x = -900 + rank * 500
    local hero = spawn("Hpal", Player(0), at(x, -1300), 0)
    local foe = spawn("hmpr", Player(1), at(x, -900))
    give(foe, paused, true)
    BlzSetUnitMaxHP(foe, 1000)
    SetWidgetLife(foe, 1000)
    SetUnitState(hero, UNIT_STATE_MANA, 200)
    teach(hero, skyfall, rank)
    wait(0.1)
    local before = GetUnitState(hero, UNIT_STATE_MANA)
    IssuePointOrder(hero, skyfall.order, x, -900)
    race(function() hurt(foe):wait() end, function() wait(3) end)
    wait(0.05)
    lost[rank] = math.floor(1000 - GetWidgetLife(foe) + 0.5)
    mana[rank] = math.floor(before - GetUnitState(hero, UNIT_STATE_MANA) + 0.5)
    local code = skyfall.code or 0
    cool[rank] = math.ceil(BlzGetUnitAbilityCooldownRemaining(hero, code))
    tips[rank] = BlzGetAbilityExtendedTooltip(code, rank - 1)
  end
  local twice = close(lost[3] / lost[1], 2, 0.05)
  check("each rank its damage", lost[1] < lost[2] and twice, table.concat(lost, " "))
  -- he gets some back meanwhile
  local costs = close(mana[1], 50) and close(mana[2], 60) and close(mana[3], 70)
  check("its mana", costs, table.concat(mana, " "))
  check("its cooldown", cool[1] == 6 and cool[2] == 5 and cool[3] == 4, table.concat(cool, " "))
  check("its text", tips[2] == "Leap to a point: 225 damage.", tips[2])
end)

scene("teach gives any ability, and takes it when nobody gives it any more", function()
  local u, ring = spawn("hfoo", Player(0), at(0, 0)), "AId3" -- the game's own: three armor
  local plain = get(u, armor)
  local function worn(): number return GetUnitAbilityLevel(u, FourCC(ring)) end
  local function giver(seconds: number): ()
    run("a giver", function()
      teach(u, ring)
      wait(seconds)
    end)
  end
  giver(0.3)
  giver(0.6)
  wait(0.1)
  check("he has it once", worn() == 1 and close(get(u, armor), plain + 3, 0.05), get(u, armor))
  wait(0.3)
  check("the first is done", worn() == 1, worn())
  wait(0.3)
  check("and the second", worn() == 0 and close(get(u, armor), plain, 0.05), get(u, armor))
  local ok, why = pcall(function() teach(u, "zzzz") end)
  local told = tostring(why):find("^scenes/spells.luau:%d+: the open map has no ability zzzz")
  check("one that the map lacks is told", not ok and told ~= nil, why)
end)

-- Lets a unit hit an ogre, and gives what each blow deals
local function blows(u: unit): {number}
  local x, y = GetUnitX(u), GetUnitY(u)
  local foe, list = spawn("ogru", Player(1), at(x - 250, y)), {} :: {number}
  give(foe, paused, true)
  multiply(foe, armor, 0)
  BlzSetUnitMaxHP(foe, 9000)
  SetWidgetLife(foe, 9000)
  hurt(foe, u):on(function(h) if h.attack then list[#list + 1] = h.amount end end)
  IssueTargetOrder(u, "attack", foe)
  return list
end

scene("what is given stays on a unit that turns into another type", function()
  local a, b = spawn("Edem", Player(0), at(0, 0)), spawn("Edem", Player(0), at(0, 300))
  local demon, ring = FourCC("Edmm"), "AId3" -- two Demon Hunters, of whom one is changed
  local function state(u: unit): string
    local worn, safe = GetUnitAbilityLevel(u, FourCC(ring)), tostring(BlzIsUnitInvulnerable(u))
    return ("armor %.1f, damage %.1f, speed %.0f, pace %.1f, height %.0f, ring %d, safe %s"):format(
      BlzGetUnitArmor(u), get(u, damage), GetUnitMoveSpeed(u), get(u, attackSpeed),
      GetUnitFlyHeight(u), worn, safe)
  end
  for _, u in ipairs { a, b } do teach(u, "AEme") end
  local s = run("a while", function()
    give(a, armor, 5)
    give(a, damage, 100)
    give(a, speed, 30)
    give(a, attackSpeed, 1)
    give(a, invulnerable, true)
    give(a, more.height, 150)
    teach(a, ring)
    wait(99)
  end)
  local function turned(): boolean
    return GetUnitTypeId(a) == demon and GetUnitTypeId(b) == demon
  end
  for _, u in ipairs { a, b } do IssueImmediateOrder(u, "metamorphosis") end
  race(function() waitUntil(turned) end, function() wait(5) end)
  check("both are demons", turned())
  wait(0.3)
  local armors, speeds = BlzGetUnitArmor(a) - BlzGetUnitArmor(b), GetUnitMoveSpeed(a)
  check("his armor", close(armors, 8, 0.05), armors)
  check("his speed", close(speeds, GetUnitMoveSpeed(b) + 30), speeds)
  check("a number of the map's own", GetUnitFlyHeight(a) == 150, GetUnitFlyHeight(a))
  check("and the rest", state(a):find("ring 1, safe true") ~= nil, state(a))
  local ones, others = blows(a), blows(b)
  wait(6)
  check("he hits more often", #ones > 1.4 * #others and #others > 2, `{#ones} and {#others}`)
  check("and by 100 more", ones[1] > 100 and others[1] < 60, `{ones[1]} and {others[1]}`)
  stop(s)
  check("then he is a demon like the other", state(a) == state(b), `{state(a)}, not {state(b)}`)
end)

scene("a paused unit that turns into another type is still paused", function()
  local u, other = spawn("ogru", Player(5), at(0, 0)), FourCC("nchg")
  SetPlayerTechResearched(Player(5), FourCC("Roch"), 1) -- Chaos needs it
  local s = run("a while", function()
    give(u, paused, true)
    UnitAddAbility(u, FourCC("Sca1"))
    wait(99)
  end)
  local function turned(): boolean return GetUnitTypeId(u) == other end
  race(function() waitUntil(turned) end, function() wait(5) end)
  check("he is another", turned(), GetObjectName(GetUnitTypeId(u)))
  wait(0.2)
  IssuePointOrder(u, "move", 500, 0)
  wait(0.5)
  check("and stands", GetUnitX(u) < 10, GetUnitX(u))
  stop(s)
  wait(0.5)
  check("until that ends", GetUnitX(u) > 50, GetUnitX(u))
end)
