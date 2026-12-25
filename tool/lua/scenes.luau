-- Plays scenes one after the other, each in a map that has just started.
local mw = ...
type Scene = { name: string, body: () -> (), file: string }
type Running = {
  scene: Scene, map: any, script: any, began: number,
  checks: number, wrong: {string}, errors: number, done: boolean,
}

local LIMIT = 60 -- seconds of the game's time
local scenes: {Scene} = {}
local now: Running? = nil
local list: {number}, asked, at, failed, checks, began = {}, 0, 0, 0, 0, 0

---Puts the names that only scenes have among the map's.
function mw.ready(map: any): ()
  scenes = {}
  rawset(map.names, "scene", function(name: string, body: () -> ())
    if now then error("a scene can't be in another", 2) end
    scenes[#scenes + 1] = { name = name, body = body, file = mw.file }
  end)
  rawset(map.names, "check", function(what: string, holds: any, saw: any)
    if not now then return end
    now.checks += 1
    if holds then return end
    now.wrong[#now.wrong + 1] = if saw == nil then what else `{what}, but saw {mw.show(saw, 0)}`
  end)
  rawset(map.names, "errors", function()
    local all = {}
    for i = (if now then now.errors else 0) + 1, #map.inner.errors do
      all[#all + 1] = map.inner.errors[i]
    end
    if now then now.errors = #map.inner.errors end
    return all
  end)
end

local function begin(): ()
  SetRandomSeed(7) -- the same chances each time, also for what files roll as they are loaded
  local map = mw.again("code/", "scenes/")
  SetRandomSeed(7)
  local scene = scenes[list[at]]
  local r: Running = {
    scene = scene, map = map, script = nil, began = os.clock(),
    checks = 0, wrong = {}, errors = 0, done = false,
  }
  now = r
  r.script = map.play(scene.name, function() scene.body() r.done = true end)
end

local function finish(r: Running): ()
  now = nil
  local why = if r.script.over then "ended before all of it was played"
    else `not over after {LIMIT} seconds`
  if not r.done then r.wrong[#r.wrong + 1] = why end
  r.map.stop() -- what goes wrong with that is the scene's too
  for i = r.errors + 1, #r.map.inner.errors do
    r.wrong[#r.wrong + 1] = "ERROR " .. r.map.inner.errors[i]
  end
  checks += r.checks
  if #r.wrong > 0 then failed += 1 end
  local word = if #r.wrong == 0 then "ok      " else "FAILED  "
  mw.tell(("%s%s (%.1f s)"):format(word, r.scene.name, r.map.core.now()))
  for _, wrong in ipairs(r.wrong) do mw.tell("        " .. wrong) end
end

---Plays the scenes whose name or file holds this text.
function mw.scenes(id: number, which: string): ()
  mw.again("code/", "scenes/")
  list, asked, at, failed, checks, began = {}, id, 0, 0, 0, os.clock()
  for i, scene in ipairs(scenes) do
    local all = scene.file:lower() .. " " .. scene.name:lower()
    if all:find(which:lower(), 1, true) then list[#list + 1] = i end
  end
end

function mw.step(): ()
  if now then
    if not now.done and not now.script.over and now.map.core.now() < LIMIT then return end
    finish(now)
  end
  if asked == 0 then return end
  at += 1
  if at <= #list then return begin() end
  mw.answer(asked, `{#list} {failed} {checks} {("%.1f"):format(os.clock() - began)}`)
  asked = 0
  if mw.first then mw.play(0) end
end
