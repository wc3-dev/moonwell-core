-- Joins the open map to the tool. The tool writes numbered files and the map looks for the next
-- one, plays the Lua in it, and writes what it has to say into numbered files of its own.
local mw = ...
local CARRIER = FourCC("AHbz") -- a file can't give the map a text, but it can set this tooltip
local asked, said, lines = 1, 1, {} :: {string}

---Says a line to the tool. One of the tool's own begins with a sign that no map writes.
function mw.tell(line: string): () lines[#lines + 1] = line end

---Answers what the tool has asked, in one line.
function mw.answer(id: number, text: string): () mw.tell(`\1{id} {text:gsub("\n", "\1")}`) end

-- A file holds what is preloaded, one `call Preload( "..." )` a line. Closing the text and going on
-- in a comment makes a line of our own of it.
local function put(name: string, text: string): ()
  text = text:gsub("~", "~~"):gsub("\r", ""):gsub("\n", "~n"):gsub("\1", "~m")
  PreloadGenClear()
  PreloadGenStart()
  for at = 1, #text, 200 do Preload("\")\n" .. text:sub(at, at + 199) .. "\n//") end
  PreloadGenEnd("mw\\" .. name .. ".txt")
end

local function write(): ()
  if #lines == 0 then return end
  put("out-" .. said, table.concat(lines, "\n"))
  said, lines = said + 1, {}
end

-- A loaded game has the numbers of when it was saved, and the game reads no file twice. So both
-- sides go on with new ones. The tool is told the old one too: what it asked since is forgotten.
local function loaded(): ()
  local was = asked
  asked = os.time() % 10000000
  said, lines = asked, { "loaded" }
  put("loaded", `{asked} {was}`)
end

local function read(): ()
  local theirs = BlzGetAbilityTooltip(CARRIER, 0)
  Preloader("mw\\in-" .. asked .. ".txt")
  local number, text = (BlzGetAbilityTooltip(CARRIER, 0) or ""):match("^(%d+)|(.*)$")
  BlzSetAbilityTooltip(CARRIER, theirs, 0)
  if tonumber(number) ~= asked then return end
  asked += 1
  local ok, problem = pcall(function()
    (assert(load(text or "", "=link", "t", _G)) :: any)(mw, asked - 1)
  end)
  if not ok then mw.answer(asked - 1, `ERROR {problem}`) end
end

---- the World Editor's things, as the World Editor placed them ----

local before: any = nil -- what there was when the map opened

local function fill(t: any, values: any): any
  for key in next, t do t[key] = nil end
  for key, value in next, values do t[key] = value end
  return t
end

local function world(): any
  local w: any = { all = GetWorldBounds(), trees = {}, variables = {}, arrays = {} }
  w.time = GetFloatGameState(GAME_STATE_TIME_OF_DAY)
  EnumDestructablesInRect(w.all, nil, function() w.trees[GetEnumDestructable()] = true end)
  for name: any, value in next, _G :: any do
    if not tostring(name):find("^udg_") then continue end
    w.variables[name] = value
    if type(value) == "table" then w.arrays[value] = fill({}, value) end
  end
  for i = 0, 27 do
    w[i] = {}
    for _, state in ipairs { PLAYER_STATE_RESOURCE_GOLD, PLAYER_STATE_RESOURCE_LUMBER } do
      w[i][state] = GetPlayerState(Player(i), state)
    end
  end
  return w
end

local function putBack(): ()
  local all, units = CreateGroup(), {} :: {unit}
  for i = 0, 27 do
    GroupEnumUnitsOfPlayer(all, Player(i), nil)
    for at = 0, BlzGroupGetSize(all) - 1 do units[#units + 1] = BlzGroupUnitAt(all, at) end
    for state, value in next, before[i] do SetPlayerState(Player(i), state, value) end
  end
  DestroyGroup(all)
  for _, u in ipairs(units) do RemoveUnit(u) end
  EnumItemsInRect(before.all, nil, function() RemoveItem(GetEnumItem()) end)
  EnumDestructablesInRect(before.all, nil, function()
    local d = GetEnumDestructable()
    if not before.trees[d] then RemoveDestructable(d) return end
    if GetWidgetLife(d) <= 0 then DestructableRestoreLife(d, GetDestructableMaxLife(d), false) end
  end)
  SetFloatGameState(GAME_STATE_TIME_OF_DAY, before.time)
  for name: any in next, _G :: any do
    if tostring(name):find("^udg_") then (_G :: any)[name] = nil end
  end
  for name, value in next, before.variables do (_G :: any)[name] = value end
  for array, held in next, before.arrays do fill(array, held) end
  for _, name in ipairs { "CreateAllItems", "CreateAllUnits" } do
    local make: any = rawget(_G, name)
    if make then (make :: any)() end
  end
end

---Ends all that plays, and loads the map again as it was when it opened.
function mw.again(...: string): any
  if mw.map then mw.map.stop() putBack() end
  return mw.fresh(...)
end

---- what the tool asks for ----

---Takes files that have changed. False stands for one that is gone.
function mw.put(files: any): ()
  for file, lua in next, files do mw.files[file] = if lua then lua else nil end
end

---Plays the map from its start.
function mw.play(id: number): ()
  local map = mw.again("code/")
  map.play("main", mw.load("code/main.luau", map.names))
  mw.answer(id, "plays")
end

local room = 0 -- for so many more values that tables hold

---A value as text that tells a reader what it is.
function mw.show(value: any, deep: number): string
  local kind = type(value)
  if kind == "string" then return if deep == 0 then value else ("%q"):format(value) end
  if kind == "userdata" then
    local name = tostring(value)
    if name:sub(1, 5) ~= "unit:" then return name end
    if GetUnitTypeId(value) == 0 then return "a unit that is gone" end
    local id = ("%s"):format(string.pack(">I4", GetUnitTypeId(value)))
    return ("%s (%s) at %.0f, %.0f with %.0f life"):format(
      GetUnitName(value), id, GetUnitX(value), GetUnitY(value), GetWidgetLife(value))
  end
  if kind ~= "table" then return tostring(value) end
  if deep == 0 then room = 60 end
  local parts = {}
  for key, held in next, value do
    room -= 1
    if deep > 3 or room < 0 then parts[#parts + 1] = "..." break end
    local name = if type(key) == "string" then key else mw.show(key, deep + 1)
    local shown = mw.show(held, deep + 1)
    parts[#parts + 1] = if key == #parts + 1 then shown else `{name} = {shown}`
  end
  return if #parts == 0 then "{}" else "{ " .. table.concat(parts, ", ") .. " }"
end

---Runs code as a script of the map, and tells what it returns. What it makes stays.
function mw.run(id: number, lua: string): ()
  local map = mw.map
  local act: any = assert(load(lua, "=do", "t", map.names))
  map.doing = map.inner.start("do", function()
    local answer = "stopped"
    map.core.atEnd(function() if answer ~= "" then mw.answer(id, answer) end end)
    local list: any = table.pack(act())
    for i = 1, list.n do list[i] = mw.show(list[i], 0) end
    answer = ""
    mw.answer(id, `OK {table.concat(list, "\t")}`)
  end, map.inner.world, true)
end

---Ends that code, when whoever asked for it has gone.
function mw.quit(id: number): ()
  mw.map.inner.stop(mw.map.doing)
  mw.answer(id, "")
end

function mw.start(): ()
  before = world()
  local loads = CreateTrigger()
  TriggerRegisterGameEvent(loads, EVENT_GAME_LOADED)
  TriggerAddAction(loads, loaded)
  mw.beat = 0
  TimerStart(CreateTimer(), 0.05, true, function()
    mw.beat += 1
    if mw.beat % 100 == 0 and #lines == 0 then mw.tell("\1") end -- shows that the game goes on
    for _, act in ipairs { read, mw.step } do
      local ok, problem = pcall(act)
      if not ok then mw.tell("ERROR " .. tostring(problem)) end
    end
    write()
  end)
  mw.tell("\1open")
  if mw.first then mw.play(0) else mw.again("code/") end
end
