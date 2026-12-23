local function close(a: number, b: number, by: number?): boolean
  return math.abs(a - b) <= (by or 0.5)
end

scene("points: at, place, around and distance", function()
  local u = spawn("hfoo", Player(0), at(300, 400), 90)
  local p = place(u)
  check("place of a unit", close(p.x, 300) and close(p.y, 400), `{p.x}, {p.y}`)
  check("place of a point is the point", place(p) == p)
  check("how far", close(distance(u, at(0, 0)), 500) and distance(p, p) == 0, distance(u, at(0, 0)))
  local up = around(u, 100, 90)
  check("90 is up", close(up.x, 300) and close(up.y, 500), `{up.x}, {up.y}`)
  check("facing", close(GetUnitFacing(u), 90, 2), GetUnitFacing(u))
end)

scene("near gives the living, and alive tells", function()
  local a, b, c = spawn("hfoo", Player(0), at(0, 0)), spawn("hfoo", Player(1), at(100, 0)),
    spawn("hfoo", Player(1), at(900, 0))
  check("two of three", #near(at(0, 0), 300) == 2, #near(at(0, 0), 300))
  local foes = near(a, 1000, function(u) return IsUnitEnemy(u, Player(0)) end)
  check("those that count", #foes == 2, #foes)
  KillUnit(b)
  check("not the dead", #near(a, 300) == 1 and not alive(b))
  RemoveUnit(c)
  wait(0.02)
  check("not the removed", not alive(c) and #near(a, 1000) == 1)
  local found = near(a, 300, function() return #near(a, 300) == 1 end)
  check("one search inside another", #found == 1 and found[1] == a, #found)
end)

scene("spawn takes a code or a type, and knows what the map lacks", function()
  local ok, why = pcall(function() spawn("zzzz", Player(0), at(0, 0)) end)
  check("an error says so", not ok and tostring(why):find("no unit type zzzz") ~= nil, why)
end)

scene("effect: at a point and on a unit", function()
  local model = "Abilities\\Spells\\Human\\DevotionAura\\DevotionAura.mdl"
  local e: effect, on: effect = nil :: any, nil :: any
  local u = spawn("hfoo", Player(0), at(0, 0))
  run("a while", function()
    e = effect(model, at(200, 100))
    on = effect(model, u, "overhead")
    local x = ask(Player(0), function() return tostring(BlzGetLocalSpecialEffectX(e)) end)
    check("it is there", x ~= nil and close(tonumber(x) or 0, 200), x)
    wait(0.1)
  end)
  wait(0.2)
end)

scene("glide: two moves at once add up", function()
  local u = spawn("hfoo", Player(0), at(-1000, -800))
  local from = now()
  run("up", function() glide(u, at(-1000, -1000), 0.4) end)
  local highest = 0
  run("looks", function()
    while true do
      highest = math.max(highest, GetUnitFlyHeight(u))
      wait(0.02)
    end
  end)
  glide(u, at(-700, -800), 0.4, 90)
  check("it takes its time", close(now() - from, 0.4, 0.03), now() - from)
  wait(0.1)
  check("both count", close(GetUnitX(u), -700, 5) and close(GetUnitY(u), -1000, 5),
    `{GetUnitX(u)}, {GetUnitY(u)}`)
  check("in an arc", close(highest, 90, 2) and close(GetUnitFlyHeight(u), 0), highest)
end)
