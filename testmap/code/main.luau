-- A small fight to look at: the Warden comes for a Paladin who has the core's spells.
local skyfall, warden = require "skyfall", require "warden"

FogEnable(false)
FogMaskEnable(false)
SetPlayerAlliance(Player(0), Player(1), ALLIANCE_PASSIVE, false)
SetPlayerAlliance(Player(1), Player(0), ALLIANCE_PASSIVE, false)

local hero = spawn("Hpal", Player(0), at(0, 0))
teach(hero, skyfall, 2)
local boss = spawn(warden.type, Player(1), at(700, 0))
IssueTargetOrder(boss, "attack", hero)
print("the Warden comes")
died(boss):wait()
print("the Warden is dead")
