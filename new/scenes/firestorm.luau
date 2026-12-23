local firestorm = require "firestorm"

scene("firestorm burns and slows whoever stands there", function()
  local hero, foe = spawn("Hpal", Player(0), at(0, 0)), spawn("hfoo", Player(1), at(400, 0))
  local walks = GetUnitMoveSpeed(foe)
  give(foe, paused, true)
  teach(hero, firestorm)
  IssuePointOrder(hero, firestorm.order, 400, 0)
  wait(2)
  check("the foe is hurt", GetWidgetLife(foe) < BlzGetUnitMaxHP(foe), GetWidgetLife(foe))
  check("and slow", GetUnitMoveSpeed(foe) < walks, GetUnitMoveSpeed(foe))
  wait(5)
  check("and quick again when the fire is out", GetUnitMoveSpeed(foe) == walks)
end)
