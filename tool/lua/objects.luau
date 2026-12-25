-- Plays in the tool, without the game: loads the map's files and gives the object data in them.
-- The game's functions are there but do nothing.
local mw = ...
local put = (_G :: any).put -- the tool's
mw.tell = function() end -- what the files print is for the game

local inner = mw.fresh("code/").inner
for _, problem in ipairs(inner.errors) do put("wrong", "", 0, problem) end
for _, object: any in ipairs(inner.objects) do
  put("object", object.kind, 0, object.value.id)
  for name, value in next, object.value do
    if type(value) == "table" then
      local levels = 0 -- one that is left out stays as it is in the game
      for i in next, value do
        local well = type(i) == "number"
        if well then levels = math.max(levels, i) end
        if not well then put("wrong", "", 0, `{object.value.id}: {name} has no level {i}`) end
      end
      for i = 1, levels do
        if value[i] ~= nil then put("field", tostring(name), i, value[i]) end
      end
    else
      put("field", tostring(name), 0, value)
    end
  end
  if object.fixed then put("fixed", "", 0, table.concat(object.fixed, " ")) end
end
