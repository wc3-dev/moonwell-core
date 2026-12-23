-- What spells and scenes here share. It uses the core's names and the game's, as any map does.
local more = {}

---Hurts a unit with an attack's magic.
function more.strike(by: unit, target: unit, amount: number): ()
  UnitDamageTarget(by, target, amount, true, false, ATTACK_TYPE_NORMAL, DAMAGE_TYPE_MAGIC, nil)
end

function more.foes(of: unit, radius: number, where: Where?): {unit}
  return near(where or of, radius, function(u) return IsUnitEnemy(u, GetOwningPlayer(of)) end)
end

function more.friends(of: unit, radius: number, where: Where?): {unit}
  return near(where or of, radius, function(u) return IsUnitAlly(u, GetOwningPlayer(of)) end)
end

---Plays an effect once.
function more.flash(model: string, where: Where): ()
  DestroyEffect(AddSpecialEffect(model, place(where).x, place(where).y))
end

---Holds an entry in a list for as long as the running script lasts.
function more.keep<T>(list: {T}, entry: T): ()
  list[#list + 1] = entry
  atEnd(function()
    for i, e in list do
      if e == entry then
        table.remove(list, i)
        return
      end
    end
  end)
end

---Waits for the next basic attack of a unit that lands.
function more.landed(by: unit): Hit
  local h: Hit
  repeat h = hit(nil, by):wait() until h.attack
  return h
end

-- events that the core does not have

more.swing = event("swing", EVENT_PLAYER_UNIT_ATTACKED, function()
  return GetAttacker(), GetTriggerUnit(), GetAttacker()
end)

more.ordered = event("ordered", {
  EVENT_PLAYER_UNIT_ISSUED_ORDER, EVENT_PLAYER_UNIT_ISSUED_POINT_ORDER,
}, function() return GetIssuedOrderId(), GetTriggerUnit() end)

---The point at a distance and in a direction: 0 is to the right, 90 up.
function more.around(where: Where, far: number, degrees: number): Point
  local p, angle = place(where), math.rad(degrees)
  return at(p.x + far * math.cos(angle), p.y + far * math.sin(angle))
end

-- numbers that the core does not have

---How large a unit is drawn: 1 is its usual size.
more.size = {
  name = "size", base = 1,
  write = function(u, value: number) -- a type's own scale differs between the graphics
    local scale = value * BlzGetUnitRealField(u, UNIT_RF_SCALING_VALUE)
    SetUnitScale(u, scale, scale, scale)
  end,
} :: Stat<unit, number>

---How much higher above the ground a unit is than usual.
more.height = {
  name = "height", base = 0,
  write = function(u, value: number)
    local crow = FourCC("Amrf") -- lets a unit that walks leave the ground
    if UnitAddAbility(u, crow) then UnitRemoveAbility(u, crow) end
    SetUnitFlyHeight(u, GetUnitDefaultFlyHeight(u) + value, 0)
  end,
} :: Stat<unit, number>

---Moves a unit in a line, or in an arc of that height, and waits until it is there.
function more.glide(u: unit, to: Where, seconds: number, arc: number?): ()
  race(function() -- a script of its own, so that the height it gives goes with it
    local steps, goal = math.max(1, math.floor(seconds / 0.02 + 0.5)), place(to)
    local dx, dy = (goal.x - GetUnitX(u)) / steps, (goal.y - GetUnitY(u)) / steps
    local lift = give(u, more.height, 0)
    for i = 1, steps do
      wait(0.02)
      SetUnitX(u, GetUnitX(u) + dx)
      SetUnitY(u, GetUnitY(u) + dy)
      lift(4 * i / steps * (1 - i / steps) * (arc or 0))
    end
  end)
end

more.lifesteal = { name = "lifesteal", base = 0 } :: Stat<unit, number>
local function posture(name: string): Stat<unit, boolean>
  return {
    name = name, base = false,
    write = function(u, yes) AddUnitAnimationProperties(u, name, yes) end,
  }
end
more.spin = posture("spin")
more.alternate = posture("alternate")

-- four features that meet in one hit and know nothing of each other
more.everyHit = false -- scenes strike with UnitDamageTarget, which is no attack to the game

function more.crit(u: unit, times: number): ()
  hit(nil, u):on(function(h) if h.attack or more.everyHit then h.times *= times end end)
end

---Gives a function that tells how much the shield still holds.
function more.shield(u: unit, holds: number): () -> number
  wound(u):on(function(w)
    local took = math.min(holds, w.amount)
    holds -= took
    w.amount -= took
  end)
  return function() return holds end
end

function more.leech(u: unit): ()
  hurt(nil, u):on(function(w)
    SetWidgetLife(u, GetWidgetLife(u) + w.amount * get(u, more.lifesteal))
  end)
end

function more.thorns(u: unit, back: number): ()
  hurt(u):on(function(w)
    if (w.attack or more.everyHit) and w.source then more.strike(u, w.source, back) end
  end)
end

return more
