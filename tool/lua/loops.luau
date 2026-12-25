-- What the tool's reader of Luau puts into the loops of a map.
local mw = ...

local function byKind(a: any, b: any): boolean
  if type(a) == type(b) then return a < b end
  return type(a) == "number"
end

-- Lua promises no order for pairs, and two computers may have different ones. This one is fixed.
local function ordered(t: any, level: number?): () -> (any, any)
  if type(t) ~= "table" then error(`a loop needs a table, not {t}`, 2) end
  local keys: {any}, sorted = {}, true
  for k in next, t do
    local kind = type(k)
    if kind ~= "number" and kind ~= "string" then
      error(`a loop over keys of the type {kind} has no fixed order: keep a list beside it`,
        level or 2)
    end
    keys[#keys + 1] = k
    sorted = sorted and k == #keys
  end
  if not sorted then table.sort(keys, byKind) end
  local i = 0
  return function()
    repeat i += 1 until keys[i] == nil or rawget(t, keys[i]) ~= nil
    return keys[i], rawget(t, keys[i])
  end
end

---Gives a map's files what their loops use: `now` tells the time of the game.
function mw.loops(names: any, now: () -> number, inner: any): ()
  -- what one computer does alone counts by itself, or the others would stop at another turn
  local all, mine = { turns = 0, moment = -1 }, { turns = 0, moment = -1 }
  -- called at each turn: a loop that goes on while the game's time stands still is stopped
  rawset(names, "LOOP", function(): ()
    local c = if inner.alone then mine else all
    c.turns += 1
    if c.turns < 3000000 then return end
    local stuck = c.moment == now()
    c.turns, c.moment = 0, now()
    if stuck then error("a loop that never waits", 2) end
  end)
  rawset(names, "ITER", function(list: any, state: any, first: any): (any, any, any)
    local own = getmetatable(list) or {}
    if own.__iter then return own.__iter(list) end
    if type(list) ~= "table" or own.__call then return list, state, first end
    return ordered(list, 3), nil, nil
  end)
  rawset(names, "pairs", ordered)
  rawset(names, "S_", function(value: any): string return tostring(value) end) -- in a `{text}`
end
