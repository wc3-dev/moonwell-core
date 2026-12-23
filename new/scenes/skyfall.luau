local skyfall = require "skyfall"

scene("skyfall hurts whoever stands there", function()
  local hero = spawn("Hpal", Player(0), at(0, 0))
  local foe = spawn("hfoo", Player(1), at(400, 0))
  teach(hero, skyfall)
  cast(hero, skyfall, place(foe))
  wait(1)
  check("the foe is hurt", GetWidgetLife(foe) < BlzGetUnitMaxHP(foe), GetWidgetLife(foe))
end)
