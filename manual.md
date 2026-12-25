# Moonwell core: the manual

A small core for Warcraft III maps, and a tool, `mw`, that plays your changes while the game runs.
A map is written in Luau, which is Lua with types, for Warcraft III: Reforged 3.0.1.

The core is how code lives in the game: how it starts, waits, hears what happens, changes things
together with other code, and takes everything back when it ends. The things in the game, such as
units, spells and panels, come from [modules](#modules) or from the game's own functions.

## Start

```
mw new mymap        makes a folder with a small map that plays
cd mymap
mw play             opens the game on it
```

Change a number in `code/main.luau` and save. The map starts over with the change within a quarter
of a second. A mistake is not played: you are told of it where you started `mw play`, with its file
and line. What `print` writes shows there too.

| Command | |
|---|---|
| `mw play` | Opens the game on the map, and plays it again at each save |
| `mw scene [name]` | Plays the scenes with that in their name or file, or all of them |
| `mw do "<code>"` | Runs code in the open game and prints what it returns. Ctrl+C ends it |
| `mw look [file]` | Saves a picture of the open game |
| `mw twin [scene]` | Plays the first minute, or scenes, as two players and compares |
| `mw stop` | Closes the game that `mw play` opened |
| `mw build` | Checks everything and writes the finished map to `build/` |

`mw play --hidden` opens the game where nothing of it shows, `--classic`, `--reforged` and
`--definitive` choose the graphics, and a second `mw play` opens the game anew. `mw scene` uses the
open game, or opens a hidden one for itself. One game is open at a time: other maps wait for it.

| In a map's folder | |
|---|---|
| `map.w3x/` | The map as the World Editor saves it, as a folder and with Lua as its script |
| `code/` | The map's code. `code/main.luau` plays when the map starts |
| `modules/` | The modules that the code uses, a folder for each |
| `scenes/` | Small situations that are played to see that things work |
| `files/` | Models, icons and sounds, under the path that they get in the map |
| `mw.json` | The map's name, and the version of the core that it is made for |

`require "spells/storm"` gives what `code/spells/storm.luau` returns. First all files in `code/` are
loaded, also one that nothing requires. Then the map plays: the scripts that they started begin, and
then `main.luau`, which is a script itself. It can wait, and what it makes stays. Code can use what
the World Editor has named, such as `gg_rct_Camp`, and read and set its variables: `udg_Score = 5`.

## Scripts

Nearly everything in a map takes time and must clean up after itself. So a map is made of scripts:
plain functions that run, wait and end.

```lua
run("fire", function()
  own(AddSpecialEffectTarget(FLAMES, boss, "chest"), DestroyEffect)
  give(boss, armor, 5)
  while GetWidgetLife(boss) > 100 do
    wait(0.5)
    SetWidgetLife(boss, GetWidgetLife(boss) - 15)
  end
end)
```

**What a script makes or changes belongs to it and is gone when it ends**: what it owns, numbers
that it gave, what it listens to, and the scripts it started. Here the flames and the armor go with
the fire, however that ends, and no line had to say so.

A script ends when its function returns, when an error stops it, or with the script that started it.
The first of these surprises people: a script that starts others and returns at once ends them too.
Let it wait for them, or start them with `detach`.

| Name | |
|---|---|
| `run(name, body)` | Starts a script in the running one, which goes on at once. Gives the script |
| `detach(name, body)` | The same, but it belongs to the map and outlives the running one |
| `stop(script)` | Ends a script, also the running one. `script.over` tells if it has ended |
| `wait(seconds)` | Waits, rounded up to steps of 0.02 seconds. `wait(math.huge)` is for ever |
| `waitUntil(see, every?)` | Waits until `see()` gives something, and gives it |
| `race(body, body, ...)` | Runs them until the first returns, ends the rest, gives its number |
| `each(members, every?):run(name, body)` | Runs `body(member)` for each member of a list |
| `during(holds, every?):run(name, body)` | Runs `body()` while `holds()` is true |
| `atEnd(undo)` | Says what to do when the running script ends |
| `own(thing, remove)` | The same for anything the game makes: `own(CreateItem(...), RemoveItem)` |
| `now()` | Seconds since the map started |

`each` looks at its list every 0.1 seconds, or as often as `every` says. Who comes into it gets a
script, which ends when they leave, not when its function returns: an aura, a camp, a burning area.
`during` does so with one thing that holds or not, such as a boss below half his life. `race` with
one body runs that and waits for it: a wave, a round. It gives 0 if errors ended all.

## Things that happen

`event` makes something that can happen from anything the game can tell. Its function gives what
happened, then to whom and by whom if that matters. If it gives `nil`, nothing has happened.

```lua
local died = event("died", EVENT_PLAYER_UNIT_DEATH, function()
  local who, by = GetTriggerUnit(), GetKillingUnit()
  return who, who, by
end)
local chat = event("chat", function(t) TriggerRegisterPlayerChatEvent(t, Player(0), "", false) end,
  function() return GetEventPlayerChatString(), GetTriggerPlayer() end)
```

Three things can be done with it:

```lua
died():on(function(who) print(GetUnitName(who)) end) -- each time, as long as the script lasts
local who = died(nil, hero):wait()                   -- waits for it, and gives what happened
died(boss):ends()                                    -- the running script ends when it happens
```

The first argument says to whom, the second by whom: `died(boss)` is his death, `died(nil, hero)`
that of anyone the hero kills, and `died()` every one. Each time that `on` hears it, its function
plays as a script of its own.

One that only your map knows of has no function: `local solved = event("solved") :: Event<string>`.
`happen(solved, "the third door", player)` tells it: what, then to whom and by whom if that matters.

What has happened already is waited for in vain. So a fourth argument can say if it has: a function
that takes to whom, and gives what happened or `nil`. Then `wait` and `ends` don't wait.

## Numbers that change

Any number of scripts can change one number, and end in any order. The number is a small table, and
can belong to a unit, a player or anything else:

```lua
local income: Stat<player, number> = { name = "income", base = 10 }

give(player, income, 5)                 -- adds, for as long as the running script lasts
multiply(player, income, 1.5)           -- multiplies, after all that is added
local bonus = give(player, income, 0)   -- gives a function that changes it meanwhile
bonus(20)
print(get(player, income))              -- what it is now, with all changes
```

One whose `base` is `true` or `false` is on while any script gives it `true`. With `write` it is a
number that the game keeps, and with `read` one that the game changes by itself too: what it adds,
such as armor by a new level, stays, and within 0.1 seconds is multiplied too. What a spell of the
game's has turned on as well goes off when both are over. Write such a number in one file and
`require` it: two that write under the same name are refused.

```lua
local armor: Stat<unit, number> = {
  name = "armor", base = 0, read = BlzGetUnitArmor, write = BlzSetUnitArmor,
}
local halted: Stat<unit, boolean> = { name = "halted", base = false, write = BlzPauseUnitEx }
```

The game drops some of this without a word, as when a unit turns into another type. `refresh(unit)`
writes all that scripts give it again, and wakes who waits for what has happened to it meanwhile. A
speed is set anew then, so its `read` must give the game's own part: `GetUnitDefaultMoveSpeed`.

## Object data

What the World Editor's Object Editor holds can be written in the code, in a file of `code/` that is
not `main.luau`: the map has it before it plays.

```lua
return object.unit {
  id = "o000", from = "ogru", name = "Iron Warden",
  hitPointsMaximumBase = 1200, defenseBase = 3, scalingValue = 1.6,
}
```

`id` is a code of your own, for a hero with a capital first, and `from` the one it is a copy of:
Ctrl+D shows codes in the World Editor. Any field there can be set, by its name in
`tool/data/fields.txt`. One with levels takes a value for all of them, or a list. So it is with
`object.item`, `object.ability`, `object.buff`, `object.upgrade`, `object.destructable` and
`object.doodad`. The game's functions know a type by a number, `FourCC(warden.id)`.

A change needs the game opened again: `mw play` says so. Code that sees to a change by itself lists
the fields that it can't change: `object.ability(data, { "hotkeyNormal" })`. `object.open(id)` gives
what the open map holds, which may be older than the code. `finished` tells if this is the map that
`mw build` wrote.

## One player

| Name | |
|---|---|
| `only(player, act)` | Acts on one computer: the camera, a sound, a text, a scoreboard, a file |
| `ask(player, see)` | Waits for the text that `see()` gives there, and gives it to everyone |

Both run on that computer alone, so they can look at the game, not change it. `ask` gives `nil` if
nobody is there.

In a game over the network every computer plays the whole map, and all must come to the same state,
or players are thrown out. The core refuses what usually causes it:

- `GetLocalPlayer` is not there. `only` and `ask` do what it was for.
- What differs between computers, such as `os.clock()`, the camera or a frame, is only read there.
- `pairs` and `for k, v in t` go in a fixed order: numbers, then texts. Other keys are refused.

`mw twin` finds much of the rest, such as a list sorted by `tostring(unit)`. It plays the map as
player 1, then as 2 with other graphics and memory, and compares units and items twice a second.

## Modules

A module brings one kind of thing into your map: units, spells, panels. It is a folder with an
`init.luau` that returns what the module offers, written like your own code: with the core's words
and the game's. So it can be read, changed, replaced or left out. The first seven are in
[moonwell-modules](https://github.com/wc3-dev/moonwell-modules), with a page for each.

Put the folder into `modules/`, or name another place in `mw.json`: `"modules": "../modules"`. Then
any file can have it, by its name after an `@`:

```lua
local Places, Units = require "@places", require "@units"

local guard = Units.spawn("hfoo", Player(0), Places.at(0, 0))
Units.died(guard):wait()
```

A capital keeps `Units` apart from a list called `units`. `@units/heroes` is the file `heroes.luau`
beside its `init.luau`. The map gets the modules that its files require, and those that these do.

A module can take over functions of the game, so that no code works against it. A line of its
`instead.txt` says what to use and for which: `Units.spawn: CreateUnit CreateUnitAtLoc`. A map with
the module is told so when it calls them. Two modules that take over the same are refused.

## Scenes

```lua
scene("who falls is heard of", function()
  local u = own(CreateUnit(Player(0), FourCC("hfoo"), 0, 0, 270), RemoveUnit)
  local heard = false
  died(u):on(function() heard = true end)
  KillUnit(u)
  wait(0.1)
  check("at once", heard)
end)
```

Each scene plays in a map that has just started, without `main.luau`, and can `require` the others.
`check(what, holds, saw?)` says what must hold, and tells what it saw if it doesn't. An error fails
a scene that does not take it with `errors()`. Work on minute twenty in a scene that sets it up.

## Good to know

- Timers, triggers and coroutines are refused, and you are told what to use instead.
- The checker tells what it is sure of. That is more where a type is written: `function(who: unit)`.
- Numbers have 32 bits. A whole number from a sum with fractions shows as `5.0`: use `math.floor`.
- An error ends its script and what that made. The others go on. A loop that never waits is stopped.
  A game that is saved and loaded goes on where it was, scripts too.
- Each save of a file starts the map over, but not the World Editor's triggers. Technologies,
  alliances, the fog and the camera's bounds stay as code left them, and removed trees stay away.
- `GetOrderTarget()` gives a unit as a widget, which events don't know: use `GetOrderTargetUnit()`.
