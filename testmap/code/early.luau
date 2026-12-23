-- Starts a script while the map's files are still loaded: `types` comes after it.
local early = { first = "nothing yet", at = -1, ran = false }

detach("early", function()
  local all = object.open("D000") ~= nil -- the last thing in types
  early.first = if all then "all files are loaded" else "some are missing"
  early.at = now()
end)

return early
