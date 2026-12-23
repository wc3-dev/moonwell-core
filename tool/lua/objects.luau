-- Plays in the tool, without the game: loads the map's files and gives the object data in them.
-- The game's functions are there but do nothing.
local mw = ...
local put = (_G :: any).put -- the tool's
mw.tell = function(text) put("tell", "", 0, text) end

for _, object: any in ipairs(mw.fresh("code/").inner.objects) do
  local function all(values: any, within: string): ()
    for name, value in next, values do
      local key = within .. name
      if key == "fields" then
        all(value, "fields.")
      elseif type(value) == "table" then
        for i, one in ipairs(value) do put("field", key, i, one) end
      elseif type(value) ~= "function" then
        put("field", key, 0, value)
      end
    end
  end
  put("object", object.kind, 0, object.value.id)
  all(object.value, "")
end
