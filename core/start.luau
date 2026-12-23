-- Starts the core. Gives a function that does it and then gives what a map's files can use.
--
-- The core's files play among the game's functions as they are, and each `function name` they
-- define is there for maps. A map's files see these names and the game's functions, with a guard on
-- those that one computer must not do alone.

-- What it takes:
--   load(file, seen)  a file of the core as a function, to run with these names
--   tell(text)        where errors and prints go
--   natives           the names of the game's functions, by what they do: changes, own, private
--   finished          whether this is the finished map
--   opened            the object data that the open map holds, by its id, if that can be older

-- the core's names that change the game
local CHANGES = "run detach stop wait waitUntil race each during atEnd own happen give multiply "
  .. "refresh only ask"
-- Lua's own that a map uses as they are
local LUA = "assert error getmetatable ipairs pcall rawequal rawget rawlen rawset select string "
  .. "table tonumber tostring type utf8"
-- those that call the map back, where the game drops an error without a word
local CALLS = "ForGroup ForForce EnumDestructablesInRect EnumItemsInRect"
-- what is refused where one computer runs alone, and where all of them run
local WHY: {[string]: string} = {
  changes = " changes the game, and here only one computer would do it",
  private = " differs from computer to computer: use it in only() or ask()",
}

return function(setup: any): any
  local raw = _G :: any
  local inner: any, core: any, names: any, known: any = {}, {}, {}, {}
  inner.tell, inner.errors = setup.tell, {}
  inner.finished, inner.opened = setup.finished == true, setup.opened
  function inner.report(problem: any, where: string): ()
    inner.errors[#inner.errors + 1] = `{problem} (in {where})`
    setup.tell("ERROR " .. inner.errors[#inner.errors])
  end

  for name, value in next, raw do core[name], known[name] = value, true end
  core.inner, known.inner = inner, true
  for _, name in ipairs { "scripts", "events", "changes", "objects", "computers" } do
    setup.load(`core/{name}.luau`, core)()
  end

  ---- the names that a map's files see ----

  -- An error with the line of the map that called a guarded function, also through a module.
  local function wrong(problem: string): ()
    for level = 4, 12 do -- pcall counts as one
      local _, place = pcall(error, "", level)
      if place ~= "" and place:sub(1, 1) ~= "@" then error(problem, level - 1) end
    end
    error(problem, 3)
  end

  local function guard(name: string, act: any, kind: string, native: boolean?): any
    local refused = if WHY[kind] then kind == "changes" else nil
    return function(...)
      if inner.alone == refused then wrong(name .. WHY[kind]) end
      if not native then return act(...) end
      local ok, value = pcall(act, ...)
      if not ok then wrong((tostring(value):gsub("'%?'", `'{name}'`, 1))) end
      return value
    end
  end

  for name, value in next, raw do if name:find("^%u") then names[name] = value end end
  for name in LUA:gmatch("%S+") do names[name] = raw[name] end
  for _, kind in ipairs { "changes", "own", "private" } do
    for name in setup.natives[kind]:gmatch("%S+") do
      if raw[name] then names[name] = guard(name, raw[name], kind, true) end
    end
  end
  for name, value in next, core do if not known[name] then names[name] = value end end
  for name in CHANGES:gmatch("%S+") do names[name] = guard(name, core[name], "changes") end
  for name in CALLS:gmatch("%S+") do
    names[name] = function(what, a, b)
      local function safe(act: any): any
        return if type(act) == "function" then function() inner.safely(name, act) end else act
      end
      raw[name](what, safe(a), safe(b))
    end
  end

  names.math, names.os = {}, {}
  for name, value in next, raw.math do names.math[name] = value end
  names.math.random = guard("math.random", raw.math.random, "changes")
  for _, name in ipairs { "clock", "date", "time" } do
    names.os[name] = guard("os." .. name, raw.os[name], "private")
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
    TimerStart(clock, 0.02, true, function() inner.safely("the clock", inner.step) end)
    inner.begin()
    return inner.start(name, body, inner.world, true)
  end
  return map
end
