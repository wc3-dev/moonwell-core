-- This plays when the map starts. Save the file, and it plays again from here.
local camp, guard = require "camp", require "guard"

local ME, FOE = Player(0), Player(1)

local died = event("died", EVENT_PLAYER_UNIT_DEATH, function()
  local who, by = GetTriggerUnit(), GetKillingUnit()
  return who, who, by
end)

-- Makes a unit that is there for as long as the running script lasts.
local function make(id: string, owner: player, x: number, y: number): unit
  return own(CreateUnit(owner, FourCC(id), x, y, 270), RemoveUnit)
end

FogMaskEnable(false)
FogEnable(false)

run("camp", function()
  camp.make(0, 0, ME)
  wait(math.huge)
end)
local hero = make("Hpal", ME, 0, -100)
for i = 1, 2 do make(guard.id, ME, 0, i * 400 - 600) end

-- a grunt every few seconds, who is gone a while after his death
while true do
  detach("grunt", function()
    local grunt = make("ogru", FOE, 1300, GetRandomReal(-400, 400))
    IssueTargetOrder(grunt, "attack", hero)
    died(grunt):wait()
    wait(5)
  end)
  wait(8)
end
