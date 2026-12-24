-- Plays in the tool, without the game: loads the map's files and gives the object data in them.
-- The game's functions are there but do nothing.
local mw = ...
local put = (_G :: any).put -- the tool's
mw.tell = function() end -- what the files print is for the game

for file in next, mw.files do mw.load(file, _G) end -- the game's Lua can read all of them
local inner = mw.fresh("code/").inner
for _, problem in ipairs(inner.errors) do put("wrong", "", 0, problem) end
for _, object: any in ipairs(inner.objects) do
  put("object", object.kind, 0, object.value.id)
  for name, value in next, object.value do
    if type(value) == "table" then
      for i, one in ipairs(value) do put("field", tostring(name), i, one) end
    else
      put("field", tostring(name), 0, value)
    end
  end
  if object.fixed then put("fixed", "", 0, true) end
  for _, name in ipairs(object.fixed or {}) do put("fixed", name, 0, true) end
end
