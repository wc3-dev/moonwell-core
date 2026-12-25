-- Starts a script while the map's files are still loaded: `types` comes after it.
local early = { first = "nothing yet", at = -1, ran = false, refused = false }
early.refused = not pcall(function() event("never")():ends() end)

detach("early", function()
  local all = object.open("D000") ~= nil -- the last thing in types
  early.first = if all then "all files are loaded" else "some are missing"
  early.at = now()
  local u = CreateUnit(Player(0), FourCC("hfoo"), 0, 0, 0)
  KillUnit(u) -- `hears` comes after this file too
  RemoveUnit(u)
end)

return early
