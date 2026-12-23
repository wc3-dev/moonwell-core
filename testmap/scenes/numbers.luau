local warden = require "warden"

local function close(a: number, b: number, by: number?): boolean
  return math.abs(a - b) <= (by or 0.05)
end

scene("give and multiply add up, and go back in any order", function()
  local u = spawn("hfoo", Player(0), at(0, 0))
  local was = GetUnitMoveSpeed(u)
  run("plus", function()
    give(u, speed, 50)
    wait(0.3)
  end)
  run("times", function()
    wait(0.1)
    multiply(u, speed, 0.8)
    wait(0.4)
  end)
  wait(0.2)
  check("both", close(GetUnitMoveSpeed(u), (was + 50) * 0.8), GetUnitMoveSpeed(u))
  check("get says the same", close(get(u, speed), (was + 50) * 0.8), get(u, speed))
  wait(0.2)
  check("the times alone", close(GetUnitMoveSpeed(u), was * 0.8), GetUnitMoveSpeed(u))
  wait(0.2)
  check("and as it was", close(GetUnitMoveSpeed(u), was), GetUnitMoveSpeed(u))
end)

scene("what is given can change meanwhile", function()
  local u = spawn("hfoo", Player(0), at(0, 0))
  local was = BlzGetUnitArmor(u)
  local more = give(u, armor, 5)
  local times = multiply(u, armor, 2)
  check("at first", close(BlzGetUnitArmor(u), (was + 5) * 2), BlzGetUnitArmor(u))
  more(1)
  times(3)
  check("later", close(BlzGetUnitArmor(u), (was + 1) * 3), BlzGetUnitArmor(u))
end)

scene("on while any script gives it", function()
  local u = spawn("hfoo", Player(0), at(-1000, 0))
  IssuePointOrder(u, "move", 0, 0)
  for i = 1, 2 do
    run("pauses", function()
      give(u, paused, true)
      give(u, invulnerable, true)
      wait(0.2 * i)
    end)
  end
  wait(0.3)
  local x = GetUnitX(u)
  check("one is left", BlzIsUnitInvulnerable(u) and get(u, paused) and x < -990, x)
  wait(0.2)
  check("none is", not BlzIsUnitInvulnerable(u) and not get(u, paused))
  wait(0.4)
  check("and he walks on", GetUnitX(u) > x + 50, GetUnitX(u))
end)

scene("a hero gains levels while his armor and damage are changed", function()
  local a, b = spawn("Hpal", Player(0), at(0, 0)), spawn("Hpal", Player(0), at(0, 300))
  run("a while", function()
    give(a, armor, 5)
    give(a, damage, 10)
    wait(0.1)
    SetHeroLevel(a, 8, false)
    SetHeroLevel(b, 8, false)
    wait(0.1)
    check("get counts the levels", close(get(a, armor), BlzGetUnitArmor(b) + 5), get(a, armor))
    wait(0.1)
  end)
  wait(0.4)
  check("his armor is as without the change", close(BlzGetUnitArmor(a), BlzGetUnitArmor(b)))
  local one, two = BlzGetUnitBaseDamage(a, 0), BlzGetUnitBaseDamage(b, 0)
  check("and his damage", one == two, `{one} and {two}`)
end)

scene("boots on a hero whose speed is changed", function()
  local a, b = spawn("Hpal", Player(0), at(0, 0)), spawn("Hpal", Player(0), at(0, 300))
  UnitAddItemById(a, FourCC("bspd"))
  UnitAddItemById(b, FourCC("bspd"))
  wait(0.1)
  run("a while", function()
    give(a, speed, 20)
    wait(0.1)
    check("both count", GetUnitMoveSpeed(a) > GetUnitMoveSpeed(b), GetUnitMoveSpeed(a))
  end)
  wait(0.2)
  local walks = GetUnitMoveSpeed(a)
  check("his speed is back", close(walks, GetUnitMoveSpeed(b), 0.5), walks)
end)

scene("height and size", function()
  local u = spawn("hfoo", Player(0), at(0, 0))
  local big = spawn(warden.type, Player(0), at(300, 0))
  run("a while", function()
    give(u, height, 120)
    multiply(big, size, 1.5)
    wait(0.1)
    check("he is in the air", close(GetUnitFlyHeight(u), 120, 1), GetUnitFlyHeight(u))
    check("get gives the size, 1 being usual", get(big, size) == 1.5 and get(u, size) == 1)
  end)
  wait(0.2)
  check("and down again", close(GetUnitFlyHeight(u), 0, 1), GetUnitFlyHeight(u))
end)

scene("numbers of the map's own", function()
  local income: Stat<player, number> = { name = "income", base = 5 }
  local lucky: Stat<unit, boolean> = { name = "lucky", base = false }
  local mana: Stat<unit, number> = {
    name = "mana", base = 0,
    read = function(u) return BlzGetUnitMaxMana(u) end,
    write = function(u, value) BlzSetUnitMaxMana(u, math.floor(value)) end,
  }
  local u = spawn("Hpal", Player(0), at(0, 0))
  local was = BlzGetUnitMaxMana(u)
  run("a while", function()
    give(Player(0), income, 10)
    multiply(Player(0), income, 2)
    give(u, lucky, true)
    give(u, mana, 100)
    wait(0.1)
  end)
  check("a player's", get(Player(0), income) == 30, get(Player(0), income))
  check("and not another's", get(Player(1), income) == 5, get(Player(1), income))
  check("a unit's", get(u, lucky))
  check("one that the game keeps", BlzGetUnitMaxMana(u) == was + 100, BlzGetUnitMaxMana(u))
  wait(0.2)
  local back = get(Player(0), income) == 5 and not get(u, lucky)
  check("all are back", back and BlzGetUnitMaxMana(u) == was)
end)

scene("a unit that goes while it is changed", function()
  local u: unit = nil :: any
  run("its owner", function()
    u = spawn("hfoo", Player(0), at(0, 0))
    wait(0.2)
  end)
  for i = 1, 3 do
    run("changes", function()
      give(u, armor, i)
      multiply(u, speed, 0.9)
      give(u, paused, true)
      wait(0.1 * i + 0.05)
    end)
  end
  wait(0.6)
  check("it is gone", not alive(u))
end)

scene("three hundred changes that cross each other leave a unit as it was", function()
  local u = spawn("Hpal", Player(0), at(300, -700))
  local numbers: {Stat<unit, number>} = { armor, damage, speed, size, height }
  local switches: {Stat<unit, boolean>} = { paused, invulnerable }
  local function state(): string
    return ("%.2f %d %.2f %.0f %s"):format(BlzGetUnitArmor(u), BlzGetUnitBaseDamage(u, 0),
      GetUnitMoveSpeed(u), GetUnitFlyHeight(u), tostring(BlzIsUnitInvulnerable(u)))
  end
  local was = state()
  for _ = 1, 300 do
    local kind, begins, lasts = GetRandomInt(1, 7), GetRandomReal(0, 1), GetRandomReal(0.05, 1)
    local plus, by = GetRandomInt(1, 9), GetRandomReal(0.5, 1.5)
    run("change", function()
      wait(begins)
      if kind > 5 then
        give(u, switches[kind - 5], true)
      elseif plus % 2 == 0 then
        give(u, numbers[kind], plus)
      else
        multiply(u, numbers[kind], by)
      end
      wait(lasts)
    end)
  end
  wait(1)
  check("meanwhile he is another", state() ~= was, state())
  wait(1.2)
  check("then as he was", state() == was, `{state()}, and was {was}`)
  IssuePointOrder(u, "move", 600, -700)
  wait(0.6)
  check("and he walks", GetUnitX(u) > 310, GetUnitX(u))
end)
