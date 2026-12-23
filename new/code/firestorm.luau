local FIRE = "Abilities\\Spells\\Human\\FlameStrike\\FlameStrike1.mdl"

return spell {
  id = "A100", name = "Firestorm", icon = "BTNFire", hotkey = "D", button = { 2, 1 },
  target = "point", range = 800, area = 250, mana = 50, cooldown = 6,
  tip = "Burns a place for five seconds. Whoever stands there is slow.",
  cast = function(c)
    effect(FIRE, c.point)
    local function foe(u: unit): boolean return IsUnitEnemy(u, GetOwningPlayer(c.caster)) end
    each(function() return near(c.point, 250, foe) end):run("burning", function(who)
      multiply(who, speed, 0.6)
      while true do
        UnitDamageTarget(c.caster, who, 20, false, false, ATTACK_TYPE_MAGIC, DAMAGE_TYPE_FIRE, nil)
        wait(0.5)
      end
    end)
    wait(5)
  end,
}
