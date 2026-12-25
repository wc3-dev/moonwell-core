-- Hears of the deaths, also of the one that the file before it brings in the map's first moment.
local plain = require "plain"

local hears = { deaths = 0 }
plain.dies():on(function() hears.deaths += 1 end)

return hears
