-- This plays when the map starts. Save the file, and it plays again from here.
local skyfall = require "skyfall"
local FIRE = "Abilities\\Spells\\Human\\FlameStrike\\FlameStrikeEmbers.mdl"

FogMaskEnable(false)
FogEnable(false)

local hero = spawn("Hpal", Player(0), at(0, 0))
teach(hero, skyfall)

-- a ring of fire that slows and burns whoever stands in it
local spot = at(500, 0)
for i = 1, 8 do effect(FIRE, around(spot, 200, i * 45)) end
each(function() return near(spot, 220) end):run("burning", function(who)
  multiply(who, speed, 0.6)
  while true do
    UnitDamageTarget(who, who, 10, false, false, ATTACK_TYPE_MAGIC, DAMAGE_TYPE_FIRE, nil)
    wait(0.5)
  end
end)

-- three grunts, again and again
while true do
  for i = 1, 3 do
    detach("grunt", function()
      local grunt = spawn("ogru", Player(1), at(1200, i * 150 - 300))
      IssueTargetOrder(grunt, "attack", hero)
      died(grunt):wait()
      wait(5)
    end)
  end
  wait(20)
end
