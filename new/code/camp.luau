-- What a camp gives its own: whoever stands by the fire is tougher, and heals while he rests.
local camp = {}

local FIRE = "Environment\\LargeBuildingFire\\LargeBuildingFire1.mdl"
local GLOW = "Abilities\\Spells\\Human\\InnerFire\\InnerFireTarget.mdl"
local REACH = 350

local armor: Stat<unit, number> = {
  name = "armor", base = 0, read = BlzGetUnitArmor, write = BlzSetUnitArmor,
}

local group = own(CreateGroup(), DestroyGroup)
local function by(x: number, y: number, owner: player): {unit}
  local all = {}
  GroupEnumUnitsInRange(group, x, y, REACH, nil)
  for i = 0, BlzGroupGetSize(group) - 1 do
    local u = BlzGroupUnitAt(group, i)
    if GetOwningPlayer(u) == owner and GetWidgetLife(u) > 0 then all[#all + 1] = u end
  end
  return all
end

---A camp is there for as long as the script that made it.
function camp.make(x: number, y: number, owner: player): ()
  own(AddSpecialEffect(FIRE, x, y), DestroyEffect)
  each(function() return by(x, y, owner) end):run("by the fire", function(who)
    give(who, armor, 5)
    own(AddSpecialEffectTarget(GLOW, who, "overhead"), DestroyEffect)
    during(function() return GetUnitCurrentOrder(who) == 0 end):run("rests", function()
      while true do
        wait(0.5)
        SetWidgetLife(who, GetWidgetLife(who) + 10)
      end
    end)
  end)
end

return camp
