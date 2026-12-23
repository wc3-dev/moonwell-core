-- This plays when the map starts. Save the file, and it plays again from here.
local firestorm = require "firestorm"
local GLOW = "Abilities\\Spells\\Human\\InnerFire\\InnerFireTarget.mdl"

FogMaskEnable(false)
FogEnable(false)

local hero = spawn("Hpal", Player(0), at(0, 0))
teach(hero, firestorm)

-- two footmen, who are tougher while they stand by him
for i = 1, 2 do spawn("hfoo", Player(0), at(0, i * 400 - 600)) end
local function friend(u: unit): boolean return u ~= hero and IsUnitAlly(u, Player(0)) end
each(function() return near(hero, 300, friend) end):run("by his side", function(who)
  give(who, armor, 3)
  effect(GLOW, who, "overhead")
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
