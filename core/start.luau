-- Starts the core. Gives a function that does it and then gives what a map's files can use.
--
-- The core's files play among the game's functions as they are, and each `function name` they
-- define is there for maps. A map's files see these names and the game's functions, with a guard on
-- those that one computer must not do alone.

export type Setup = {
  load: (file: string, seen: any) -> () -> any, -- a file of the core, to run with these names
  tell: (string) -> (), -- where errors and prints go
  natives: {[string]: string}, -- the names of the game's functions, by what they do
  spells: any, -- the spells that the open map has: id -> { target, ranks, order }
  blank: (any) -> (), fit: (unit, any) -> (), -- for spells newer than the open map
  frames: any, -- frames of code that has ended
}

-- the core's names that change the game
local CHANGES = "run detach stop wait waitUntil race each during atEnd own happen give multiply "
  .. "spawn effect glide teach cast show only ask"
-- Lua's own that a map uses as they are
local LUA = "assert error getmetatable ipairs pcall rawequal rawget rawlen rawset select string "
  .. "table tonumber tostring type utf8"
-- those that call the map back, where the game drops an error without a word
local CALLS = "ForGroup ForForce EnumDestructablesInRect EnumItemsInRect"
local WHY: {[string]: string} = {
  changes = " changes the game, and here only one computer would do it",
  own = " does something, and this may only look: use only()",
  private = " differs from computer to computer: use it in show(), only() or ask()",
}

return function(setup: Setup): any
  local raw = _G :: any
  local inner: any, core: any, names: any, known: any = {}, {}, {}, {}
  inner.tell, inner.spells, inner.frames = setup.tell, setup.spells, setup.frames
  inner.blank, inner.fit, inner.rawPairs, inner.errors = setup.blank, setup.fit, raw.pairs, {}
  function inner.report(problem: any, where: string): ()
    inner.errors[#inner.errors + 1] = `{problem} (in {where})`
    setup.tell("ERROR " .. inner.errors[#inner.errors])
  end

  local turns = 0 -- a loop that turns three million times without the game going on is stopped
  function names.LOOP(): ()
    turns += 1
    if turns < 3000000 then return end
    turns = 0
    error("a loop that never waits", 2)
  end
  function names.ITER(list: any, state: any, first: any): (any, any, any)
    if type(list) == "table" then return inner.pairs(list), nil, nil end
    return list, state, first
  end

  for name, value in next, raw do core[name] = value end
  core.inner = inner
  for name in next, core do known[name] = true end
  for _, name in ipairs { "scripts", "events", "numbers", "world", "objects", "player" } do
    setup.load(`core/{name}.luau`, core)()
  end

  ---- the names that a map's files see ----

  local function guard(name: string, act: any, kind: string, native: boolean): ()
    names[name] = function(...)
      local mode = inner.mode
      local may = kind ~= "private"
      if mode ~= "game" then may = not may or (kind == "own" and mode == "own") end
      if not may then error(name .. WHY[kind], 2) end
      if not native then return act(...) end
      local ok, value = pcall(act, ...)
      if ok then return value end
      error((tostring(value):gsub("'%?'", `'{name}'`, 1)), 2) -- told where the map called it
    end
  end

  for name, value in next, raw do if name:find("^%u") then names[name] = value end end
  for name in LUA:gmatch("%S+") do names[name] = raw[name] end
  for kind in next, WHY do
    for name in setup.natives[kind]:gmatch("%S+") do
      if raw[name] then guard(name, raw[name], kind, true) end
    end
  end
  for name, value in next, core do if not known[name] then names[name] = value end end
  for name in CHANGES:gmatch("%S+") do guard(name, core[name], "changes", false) end
  guard("RemoveUnit", inner.remove, "changes", false)
  for name in CALLS:gmatch("%S+") do
    names[name] = function(what, a, b)
      local function safe(act: any): any
        return if type(act) == "function" then function() inner.safely(name, act) end else act
      end
      raw[name](what, safe(a), safe(b))
    end
  end

  names.pairs, names.math, names.os = inner.pairs, {}, {}
  for name, value in next, raw.math do names.math[name] = value end
  guard("math.random", raw.math.random, "changes", false)
  names.math.random = names["math.random"]
  for name in ("clock date time"):gmatch("%S+") do
    guard("os." .. name, raw.os[name], "private", false)
    names.os[name] = names["os." .. name]
  end
  function names.setmetatable(t: any, meta: any): any
    if meta and (meta.__gc or meta.__mode) then error("__gc and __mode differ by computer", 2) end
    return setmetatable(t, meta)
  end
  function names.print(...: any): ()
    local list: any = table.pack(...)
    for i = 1, list.n do list[i] = tostring(list[i]) end
    setup.tell(table.concat(list, "\t"))
  end
  setmetatable(names, {
    __index = function(_, name)
      if name:find("^gg_") or name:find("^udg_") then return raw[name] end -- the World Editor's
      error(`there is no {name}`, 2)
    end,
    __newindex = function(_, name) error(`{name} is not known here: write local {name}`, 2) end,
  })

  ---- what the tool does with it ----

  local map: any = { core = core, names = names, inner = inner }
  function map.stop(): () core.stop(inner.world) end

  ---Begins the clock, and plays a function as the map's first script.
  function map.play(name: string, body: () -> ()): any
    local clock = CreateTimer()
    core.own(clock, function() DestroyTimer(clock) end)
    TimerStart(clock, 0.02, true, function()
      turns = 0
      inner.safely("the clock", inner.step)
    end)
    inner.listen()
    return inner.start(name, body, inner.world, true)
  end
  return map
end
