return spell {
  id = "A100", name = "Skyfall", icon = "BTNStomp", hotkey = "D", button = { 2, 1 },
  target = "point", range = 800, area = 250, mana = 50, cooldown = 6,
  tip = "Leaps to a point and hurts whoever stands there.",
  cast = function(c)
    give(c.caster, paused, true)
    glide(c.caster, c.point, 0.5, 110)
    for _, foe in near(c.point, 250) do
      if foe ~= c.caster then
        UnitDamageTarget(c.caster, foe, 100, false, false, ATTACK_TYPE_MAGIC, DAMAGE_TYPE_MAGIC, nil)
      end
    end
  end,
}
