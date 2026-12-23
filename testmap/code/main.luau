-- Two crowds that walk about, fight, fall and come again, each soldier by a script of his own.
-- `mw twin` plays it as two players, who must see the same.
local plain = require "plain"

local A, B = Player(0), Player(1)
local pace: Stat<unit, number> = {
  name = "pace", base = 0, read = GetUnitDefaultMoveSpeed, write = SetUnitMoveSpeed,
}
local halted: Stat<unit, boolean> = { name = "halted", base = false, write = BlzPauseUnitEx }
local fallen = event("fallen") :: Event<unit> -- told of a soldier by who killed him

FogEnable(false)
FogMaskEnable(false)

local all: {unit} = {} -- those that stand, the oldest first

local function soldier(id: string, owner: player, side: number): ()
  local u = plain.unit(id, owner, side * 900, GetRandomReal(-600, 600))
  table.insert(all, u)
  atEnd(function()
    for i, one in ipairs(all) do if one == u then table.remove(all, i) end end
  end)
  run("walks", function()
    while true do
      local x, y = GetRandomReal(-300, 300), GetRandomReal(-600, 600)
      race(function() IssuePointOrder(u, "attack", x, y) end)
      wait(GetRandomReal(0.5, 3))
    end
  end)
  fallen(nil, u):on(function(who) -- each foe that he fells makes him faster for a while
    print(`{GetUnitName(u)} of player {GetPlayerId(owner) + 1} felled {GetUnitName(who)}`)
    multiply(u, pace, 1.3)
    SetWidgetLife(u, GetWidgetLife(u) + GetRandomReal(20, 100))
    wait(GetRandomReal(2, 6))
  end)
  plain.dies(u):wait()
end

for i = 1, 60 do
  run("soldier", function()
    wait(i / 10)
    while true do
      race(function() soldier(if i % 2 == 0 then "ogru" else "hfoo", if i % 2 == 0 then B else A,
        if i % 2 == 0 then 1 else -1) end)
      wait(GetRandomReal(0.5, 4))
    end
  end)
end
plain.dies():on(function(d) if d.killer then happen(fallen, d.unit, d.unit, d.killer) end end)

-- those who are nearest to the middle are tougher
each(function(): {unit}
  local near = {}
  for _, u in ipairs(all) do
    if GetUnitX(u) ^ 2 + GetUnitY(u) ^ 2 < 250 ^ 2 then near[#near + 1] = u end
  end
  return near
end):run("in the middle", function(u) give(u, plain.armor, 3) end)

-- scripts that meddle with everyone
for i = 1, 8 do
  run("meddler", function()
    while true do
      wait(GetRandomReal(0.1, 1))
      local u = all[GetRandomInt(1, math.max(1, #all))]
      if u then
        detach("meddles", function()
          plain.dies(u):ends()
          if i % 2 == 0 then give(u, halted, true) end
          multiply(u, pace, GetRandomReal(0.6, 1.6))
          wait(GetRandomReal(0.2, 2))
        end)
      end
    end
  end)
end

-- what each computer shows is its own
for i, p in { A, B } do
  run("sees", function()
    while true do
      only(p, function()
        ClearTextMessages()
        DisplayTimedTextToPlayer(p, 0, 0, 1, `player {i}, clock {os.clock()}`)
      end)
      wait(0.1)
    end
  end)
end

-- what one computer alone knows decides where a rifleman stands, for everyone
local rifle = plain.unit("hrif", A, -900, -900)
while true do
  local clock = tonumber(ask(A, function() return ("%.4f"):format(os.clock()) end) or "") or 0
  SetUnitX(rifle, -900 + clock * 100 % 100)
  SetUnitY(rifle, -900 + clock * 10000 % 100)
  wait(0.4)
end
