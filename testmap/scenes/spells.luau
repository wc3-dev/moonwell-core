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
  check("the hero takes the order", cast(hero, skyfall, at(500, 0)))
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
  cast(hero, skyfall, at(600, 0))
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
    cast(hero, skyfall, at(x, -900))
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
