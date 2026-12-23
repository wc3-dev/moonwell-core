-- Starts the core and then a map's files. Gives a function that does it.
--
-- The core's files play among the game's functions as they are, and each `function name` they
-- define is there for maps. A map's files see these names and the game's functions, with a guard on
-- those that one computer must not do alone.

-- the core's names that change the game
local CHANGES = "run detach stop wait waitUntil race each during atEnd own happen give multiply "
  .. "spawn effect glide teach cast show only ask"
-- Lua's own that a map uses as they are
local LUA = "assert error getmetatable ipairs pcall rawequal rawget rawlen rawset select string "
  .. "table tonumber tostring type utf8"
local WHY: {[string]: string} = {
  changes = " changes the game, and here only one computer would do it",
  own = " does something, and this may only look: use only()",
  private = " differs from computer to computer: use it in show(), only() or ask()",
}

export type Setup = {
  files: {[string]: string}, -- the core's, the map's and their Lua
  tell: (string) -> (), -- where errors and prints go
  natives: {[string]: string}, -- the names of the game's functions, by what they do
  spells: any, -- what the open map holds: code -> { order }
  frames: any, -- frames of code that has ended
}

return function(setup: Setup): any
  local raw, files = _G :: any, setup.files
  local inner: any, core: any, names: any = {}, {}, {}
  inner.tell, inner.spells, inner.frames = setup.tell, setup.spells, setup.frames
  inner.rawPairs, inner.errors = raw.pairs, {}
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

  local function load(file: string, seen: any): () -> any
    local code, problem = raw.load(files[file], "=" .. file, "t", seen)
    return code or error(problem, 0)
  end
  for name, value in next, raw do core[name] = value end
  core.inner, core.LOOP, core.ITER = inner, names.LOOP, names.ITER
  local known = {}
  for name in next, core do known[name] = true end
  for _, name in ipairs { "scripts", "events", "numbers", "world", "objects", "player" } do
    load(`core/{name}.luau`, core)()
  end

  ---- the names that a map's files see ----

  local function guard(name: string, act: any, kind: string, native: boolean): any
    return function(...)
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
      if raw[name] then names[name] = guard(name, raw[name], kind, true) end
    end
  end
  for name, value in next, core do if not known[name] then names[name] = value end end
  for name in CHANGES:gmatch("%S+") do names[name] = guard(name, core[name], "changes", false) end
  names.RemoveUnit = guard("RemoveUnit", inner.remove, "changes", false)
  names.pairs = inner.pairs
  -- these call the map back, and the game drops an error there without a word
  for name in ("ForGroup ForForce EnumDestructablesInRect EnumItemsInRect"):gmatch("%S+") do
    local function safe(act: any): any
      return if type(act) == "function" then function() inner.safely(name, act) end else act
    end
    names[name] = function(what, a, b) raw[name](what, safe(a), safe(b)) end
  end

  names.math, names.os = {}, {}
  for name, value in next, raw.math do names.math[name] = value end
  names.math.random = guard("math.random", raw.math.random, "changes", false)
  for _, name in ipairs { "clock", "date", "time" } do
    names.os[name] = guard("os." .. name, raw.os[name], "private", false)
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

  ---- the map's files ----

  local kept: any, loading: any = {}, {}
  local function need(file: string): any
    if kept[file] ~= nil then return kept[file] end
    if loading[file] then error(`{file} is needed to load itself`, 3) end
    if not files[file] then error(`there is no {file}`, 3) end
    loading[file] = true
    local value = nil
    inner.safely(file, function() value = load(file, names)() end)
    kept[file] = if value == nil then true else value
    return kept[file]
  end
  function names.require(name: string): any return need(`code/{name}.luau`) end
  setmetatable(names, {
    __index = function(_, name)
      if name:find("^gg_") or name:find("^udg_") then return raw[name] end -- the World Editor's
      error(`there is no {name}`, 2)
    end,
    __newindex = function(_, name) error(`{name} is not known here: write local {name}`, 2) end,
  })

  local map: any = { core = core, names = names, inner = inner, load = load }
  function map.stop(): () core.stop(inner.world) end

  ---Loads every file whose name begins so, in the order of their names.
  function map.need(folder: string): ()
    local list = {}
    for file in next, files do
      if file:sub(1, #folder) == folder and file ~= "code/main.luau" then list[#list + 1] = file end
    end
    table.sort(list)
    for _, file in ipairs(list) do need(file) end
  end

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
