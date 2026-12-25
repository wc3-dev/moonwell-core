-- Starts a map: first the World Editor's own start, then the core, then the map's code.
-- `mw` holds the files as Lua and what the tool knows of the game and of the open map.
local mw = ...

function mw.load(file: string, seen: any): () -> any
  local code, problem = load(mw.files[file], "=" .. file, "t", seen)
  return code or error(problem, 0)
end

-- The file that `require` means: `code/a/b.luau`, or one of a module, which begins with an @.
local function path(name: string): string
  if name:sub(1, 1) ~= "@" then return `code/{name}.luau` end
  return if name:find("/") then `{name}.luau` else `{name}/init.luau`
end

-- Every file is loaded once, in the order of the names, also one that nothing requires.
local function loader(map: any): (string) -> any
  local kept: any, loading: any = {}, {}
  local function need(file: string): any
    if kept[file] ~= nil then return kept[file] end
    if loading[file] then error(`{file} is needed to load itself`, 2) end
    if not mw.files[file] then error(`there is no {file}`, 2) end
    local value, before = nil, mw.file
    loading[file], mw.file = true, file
    map.inner.safely(file, function() value = mw.load(file, map.names)() end)
    mw.file = before
    kept[file] = if value == nil then true else value
    return kept[file]
  end
  return need
end

---Starts the core anew and loads all files of the map in these folders, but for `main`.
function mw.fresh(...: string): any
  local map = mw.load("core/start.luau", _G)()(mw)
  mw.map = map
  mw.loops(map.names, map.core.now, map.inner)
  local need, list = loader(map), {} :: {string}
  rawset(map.names, "require", function(name) return need(path(name)) end)
  if mw.ready then mw.ready(map) end
  for file: string in next, mw.files do
    for _, folder in ipairs { ... } do
      local ours = file:sub(1, #folder) == folder and file ~= "code/main.luau"
      if ours then list[#list + 1] = file end
    end
  end
  table.sort(list)
  for _, file in ipairs(list) do need(file) end
  if not mw.opened then -- the code is still what the map was made from
    mw.opened = {}
    for _, o in ipairs(map.inner.objects) do mw.opened[o.value.id] = o.value end
  end
  return map
end

---Plays `code/main.luau` in a map that starts anew.
function mw.main(): ()
  local map = mw.fresh("code/")
  map.play("main", mw.load("code/main.luau", map.names))
end

-- What happens with errors and prints. A map in development does it in another way.
mw.tell = mw.tell or function(text)
  DisplayTimedTextToPlayer(GetLocalPlayer(), 0, 0, 30, text)
end

if main then
  local theirs = main
  function main(): ()
    theirs()
    local once = CreateTimer()
    TimerStart(once, 0, false, function()
      DestroyTimer(once)
      local ok, problem = pcall(mw.start or mw.main)
      if not ok then mw.tell("ERROR " .. tostring(problem)) end
    end)
  end
end
