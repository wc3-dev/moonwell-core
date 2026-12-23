-- What the tool's reader of Luau and the core see to in a map's own code.
local plain = require "plain"

scene("pairs goes in a fixed order", function()
  local words, order = {} :: {[string]: number}, {} :: {string}
  for i, w in { "pear", "fig", "apple", "plum" } do words[w] = i end
  for w in words do table.insert(order, w) end
  local all = table.concat(order, " ")
  check("by the letters", all == "apple fig pear plum", all)
  local mixed: {[any]: any}, keys = { [3] = 1, [1] = 1, b = 1, a = 1, [-2] = 1 }, {} :: {string}
  for k in mixed do table.insert(keys, tostring(k)) end
  check("numbers first", table.concat(keys, " ") == "-2 1 3 a b", table.concat(keys, " "))
  local ok, why = pcall(function() for _ in { [Player(0)] = 1 } :: {[any]: any} do end end)
  check("units as keys are refused", not ok and tostring(why):find("no fixed order") ~= nil, why)
end)

scene("an entry can go while a loop goes over it", function()
  local t, seen = { a = 1, b = 2, c = 3 } :: {[string]: number}, {} :: {string}
  for k in t do
    table.insert(seen, k)
    if k == "a" then t.b = nil end
  end
  check("the one that went is left out", table.concat(seen, " ") == "a c", table.concat(seen, " "))
end)

scene("a mistake with a name of the game's says which", function()
  local ok, why = pcall(function() KillUnit((5 :: any) :: unit) end)
  local told = tostring(why):find("^scenes/loops.luau:%d+: .*KillUnit")
  check("with its line", not ok and told ~= nil, why)
  ok, why = pcall(function()
    local all: any = getmetatable("").__index
    all.nothing()
  end)
  check("a name that isn't there", not ok, why)
end)

scene("errors in what the game calls are told", function()
  local group = own(CreateGroup(), DestroyGroup)
  GroupAddUnit(group, plain.unit("hfoo", Player(0), 0, 0))
  ForGroup(group, function() error("in the group") end)
  local told = errors()
  check("not lost", #told == 1 and told[1]:find("in the group") ~= nil, told[1])
end)

scene("weak tables and finalizers are refused", function()
  local ok = pcall(function() setmetatable({}, { __mode = "k" }) end)
  local also = pcall(function() setmetatable({}, { __gc = function() end }) end)
  check("both", not ok and not also)
end)
