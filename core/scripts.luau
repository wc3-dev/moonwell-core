-- Scripts: functions that run, wait and end. What a script made is gone when it ends.

export type Script = {
  name: string, over: boolean,
  parent: Script?, made: {any}, stays: boolean, thread: thread?, turn: number, began: number,
}

local TICK = 0.02
local tick, ending = 0, 0

local function new(name: string, parent: Script?, stays: boolean): Script
  return { name = name, parent = parent, stays = stays, made = {}, over = false,
    thread = nil, turn = 0, began = tick }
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

-- What a script starts in the moment that it ends never gets to do much. That is told once.
local noted: {[string]: boolean} = {}
local function note(child: Script): ()
  local name = path(child)
  if child.began ~= tick or noted[name] or world.over then return end
  noted[name] = true
  inner.tell(`NOTE {name} ended as it began, since the script that started it was over: `
    .. "let that one wait, or use detach")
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
    for _, child in ipairs(s.made) do -- one that is over already ended by itself
      if type(child) == "table" and not child.over then note(child) end
    end
    stop(s)
  end
end

-- What the map's files start as they are loaded begins when all of them are there.
local playing, early = false, {} :: {Script}

local function start(name: string, body: () -> (), parent: Script, stays: boolean): Script
  if inner.alone then error(`{name}: only one computer would run it`, 2) end
  local s = new(name, parent, stays)
  s.thread, s.over = coroutine.create(body), parent.over
  if s.over then
    note(s)
  else
    parent.made[#parent.made + 1] = s
    if playing then resume(s) else early[#early + 1] = s end
  end
  return s
end

---All files of the map are loaded: now it plays.
function inner.begin(): ()
  playing = true
  for _, s in ipairs(early) do if not s.over then resume(s) end end
end
function inner.playing(): boolean return playing end

---Starts a script in the running one. It ends when its body returns, or with that one.
function run(name: string, body: () -> ()): Script return start(name, body, current, false) end

---Starts a script that belongs to the map and outlives the running one.
function detach(name: string, body: () -> ()): Script return start(name, body, world, false) end

---Ends a script and all it made, the newest first.
function stop(script: Script): ()
  if script.over then return end
  script.over = true
  local before = current
  while #script.made > 0 do
    local last = table.remove(script.made)
    if type(last) == "table" then stop(last) continue end
    current = script -- so that what is made now goes at once
    ending += 1
    local ok, problem = pcall(last)
    ending -= 1
    current = before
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
  if thing == nil then error("there is nothing to own: the game has not made it", 2) end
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

---Waits this many seconds of game time, or with `math.huge` until the script is ended.
function wait(seconds: number): ()
  local s = inner.sleep()
  if seconds < math.huge then
    local at = tick + math.max(1, math.ceil(seconds / TICK - 0.001))
    wakes[at] = wakes[at] or {}
    table.insert(wakes[at], { script = s, turn = s.turn })
  end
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
        local has: {[T]: Script} = {}
        local list = { table.unpack(members() or error("its list is nil", 0)) } -- it may change
        for _, m in ipairs(list) do has[m] = scripts[m] end
        for _, m in ipairs(had) do if not has[m] then stop(scripts[m]) end end
        for _, m in ipairs(list) do
          has[m] = has[m] or start(name, function() body(m) end, me, true)
        end
        scripts, had = has, list
        wait(every or 0.1)
      end
    end)
  end
  return { run = go }
end

---Something that holds or not. With `:run(name, body)` the body runs while it holds, and again each
---time that it holds again.
function during(holds: () -> boolean, every: number?): During
  return each(function() return if holds() then { true } else {} end, every) :: any
end

---- for the rest of the core ----

inner.world, inner.start, inner.resume = world, start, resume
function inner.current(): Script return current end

---Runs a function that the game calls: the game drops an error without a word. It does so for the
---map, or if it `stays` for the script that had the game call it.
function inner.safely(what: string, act: () -> (), stays: boolean?): ()
  local before = current
  if not stays then current = world end
  local ok, problem = pcall(act)
  current = before
  if not ok then inner.report(problem, what) end
end
