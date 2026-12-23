-- Scripts: functions that run, wait and end. What a script made is gone when it ends.

export type Script = {
  name: string, over: boolean,
  parent: Script?, made: {any}, stays: boolean, thread: thread?, turn: number, began: number,
}

local TICK = 0.02
local tick, live, started, ending = 0, 0, 0, 0

local function new(name: string, parent: Script?, stays: boolean): Script
  return {
    name = name, over = false,
    parent = parent, made = {}, stays = stays, thread = nil, turn = 0, began = tick,
  }
end

local world = new("map", nil, true) -- the whole map: ending it takes everything back
local current = world

local function path(s: Script): string
  return if s.parent then path(s.parent) .. " > " .. s.name else s.name
end

function inner.forget(list: {any}, entry: any): ()
  for i = #list, 1, -1 do
    if list[i] == entry then table.remove(list, i) return end
  end
end

-- What a script started in the moment that it ended never got to do much. That is told once.
local noted: {[string]: boolean} = {}
local function warn(s: Script): ()
  for _, child in ipairs(s.made) do
    local name = if type(child) == "table" and child.began == tick then path(child) else nil
    if name and not noted[name] then
      noted[name] = true
      inner.tell(`NOTE {name} ended as it began, since the script that started it was over: `
        .. "let that one wait, or use detach")
    end
  end
end

local function resume(s: Script, value: any): ()
  local before, ends = current, ending
  current, ending = s, 0
  local ok, problem = coroutine.resume(s.thread :: thread, value)
  current, ending = before, ends
  if not ok then
    inner.report(problem, path(s))
    stop(s)
  elseif coroutine.status(s.thread :: thread) == "dead" and not s.stays then
    warn(s)
    stop(s)
  end
end

local function start(name: string, body: () -> (), parent: Script, stays: boolean): Script
  local s = new(name, parent, stays)
  s.thread = coroutine.create(body)
  started += 1
  live += 1
  parent.made[#parent.made + 1] = s
  if parent.over then stop(s) else resume(s) end
  return s
end

---Starts a script in the running one. It ends when its body returns, or with that one.
function run(name: string, body: () -> ()): Script return start(name, body, current, false) end

---Starts a script that belongs to the map and outlives the running one.
function detach(name: string, body: () -> ()): Script return start(name, body, world, false) end

---Ends a script and all it made, the newest first.
function stop(script: Script): ()
  if script.over then return end
  script.over = true
  live -= 1
  while #script.made > 0 do
    local last = table.remove(script.made)
    if type(last) == "table" then stop(last) continue end
    ending += 1
    local ok, problem = pcall(last)
    ending -= 1
    if not ok then inner.report(problem, path(script) .. ", as it ends") end
  end
  if script.parent and not script.parent.over then inner.forget(script.parent.made, script) end
end

---Says what to do when the running script ends.
function atEnd(undo: () -> ()): ()
  if current.over then undo() else current.made[#current.made + 1] = undo end
end

---Keeps a thing for as long as the running script lasts. Then it goes in the way given.
function own<T>(thing: T, remove: (T) -> ...any): T
  atEnd(function() remove(thing) end)
  return thing
end

---- time ----

-- The scripts that wait, by the step of the clock that wakes them.
local wakes: {[number]: {{ script: Script, turn: number }}} = {}

function inner.step(): ()
  tick += 1
  for _, wake in ipairs(wakes[tick] or {}) do
    if not wake.script.over and wake.script.turn == wake.turn then resume(wake.script) end
  end
  wakes[tick] = nil
end

---Seconds since the map started.
function now(): number return tick * TICK end

-- The running script goes to sleep. Whoever wakes it shows that it is still the same sleep.
function inner.sleep(): Script
  if ending > 0 then error("a script can't wait as it ends", 3) end
  if not coroutine.isyieldable() or current == world then error("only a script can wait", 3) end
  current.turn += 1
  return current
end

---Waits this many seconds of game time.
function wait(seconds: number): ()
  local s = inner.sleep()
  local at = tick + math.max(1, math.ceil(seconds / TICK - 0.001))
  wakes[at] = wakes[at] or {}
  table.insert(wakes[at], { script = s, turn = s.turn })
  coroutine.yield()
end

---Waits until `see` gives something, and gives it. Looks every 0.1 seconds, or as often as asked.
function waitUntil<T>(see: () -> T?, every: number?): T
  while true do
    local seen = see()
    if seen then return seen :: any end
    wait(every or 0.1)
  end
end

export type Each<T> = { run: (self: Each<T>, name: string, body: (T) -> ()) -> Script }
export type During = { run: (self: During, name: string, body: () -> ()) -> Script }

---The members of a list that is looked at again and again. With `:run(name, body)` each of them has
---a script of its own, which ends when it is no longer in the list.
function each<T>(members: () -> {T}, every: number?): Each<T>
  local function go(_: any, name: string, body: (T) -> ()): Script
    return run(name, function()
      local scripts: {[T]: Script}, had: {T}, me = {}, {}, current
      while true do
        local list, here = members(), {} :: {[T]: boolean}
        for _, m in ipairs(list) do here[m] = true end
        for _, m in ipairs(had) do
          if not here[m] then
            stop(scripts[m])
            scripts[m] = nil
          end
        end
        had = {}
        for _, m in ipairs(list) do
          if not here[m] then continue end -- it is in the list twice
          here[m], had[#had + 1] = false, m
          scripts[m] = scripts[m] or start(name, function() body(m) end, me, true)
        end
        wait(every or 0.1)
      end
    end)
  end
  return { run = go }
end

local HERE: {boolean}, GONE: {boolean} = { true }, {}
---Something that holds or not. With `:run(name, body)` the body runs while it holds, and again each
---time that it holds again.
function during(holds: () -> boolean, every: number?): During
  return each(function() return if holds() then HERE else GONE end, every) :: any
end

---- for the rest of the core ----

inner.world, inner.start, inner.resume = world, start, resume
function inner.current(): Script return current end
function inner.counts(): (number, number) return live, started end

---Runs a function that the game calls, for the map: the game drops an error without a word.
function inner.safely(what: string, act: () -> ()): ()
  local before = current
  current = world
  local ok, problem = pcall(act)
  current = before
  if not ok then inner.report(problem, what) end
end

local function byKind(a: any, b: any): boolean
  if type(a) == type(b) then return a < b end
  return type(a) == "number"
end

---Lua promises no order for pairs, and two computers may have different ones. This one is fixed.
function inner.pairs(t: any): () -> (any, any)
  local keys: {any}, sorted = {}, true
  for k in inner.rawPairs(t) do
    local kind = type(k)
    if kind ~= "number" and kind ~= "string" then
      error(`a loop over keys of the type {kind} has no fixed order: keep a list beside it`, 2)
    end
    keys[#keys + 1] = k
    sorted = sorted and k == #keys
  end
  if not sorted then table.sort(keys, byKind) end
  local i = 0
  return function()
    repeat i += 1 until keys[i] == nil or t[keys[i]] ~= nil
    return keys[i], t[keys[i]]
  end
end
