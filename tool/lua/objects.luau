-- Plays in the tool, without the game: loads the map's files and gives the object data in them.
-- The game's functions are there but do nothing.
local mw = ...
local put = (_G :: any).put -- the tool's
mw.tell = function(text) put("tell", "", 0, text) end

for _, object: any in ipairs(mw.fresh("code/").inner.objects) do
  put("object", object.kind, 0, object.value.id)
  for name, value in next, object.value do
    if type(value) == "table" then
      for i, one in ipairs(value) do put("field", name, i, one) end
    else
      put("field", name, 0, value)
    end
  end
  if object.fixed then put("fixed", "", 0, true) end
  for _, name in ipairs(object.fixed or {}) do put("fixed", name, 0, true) end
end
