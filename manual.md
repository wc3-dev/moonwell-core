# Moonwell core: the manual

A small core for Warcraft III maps, and a tool, `mw`, that plays your changes while the game runs.
A map is written in Luau, which is Lua with types. The game is Warcraft III: Reforged 3.0.1.

This is the whole manual. It stays under 300 lines, and the core stays under 60 names.

## Start

```
mw new mymap        a folder with a small map that plays
cd mymap
mw play             opens the game on it
```

Change a number in `code/main.luau` and save. The map starts over with the change 0.1 to 0.2 seconds
later. A mistake is told where you started `mw play`, with its file and line, and is not played.

| Command | |
|---|---|
| `mw play` | Opens the game on the map. Each save plays it again. `--hidden`: nothing shows on the screen |
| `mw scene [name]` | Plays the scenes with that name, or all, and tells what held |
| `mw do "<code>"` | Runs code in the open game and prints what it returns |
| `mw look [file]` | Saves a picture of the open game, also of a hidden one |
| `mw twin [scene]` | Plays as two different players, and tells the first moment the two games differ |
| `mw stop` | Closes the game that `mw play` opened |
| `mw build` | Checks everything and writes the finished map to `build/` |

`mw scene` uses the open game. If none is open it opens a hidden one and closes it afterwards.

| In a map's folder | |
|---|---|
| `map.w3x/` | The map as the World Editor saves it: terrain, placed things, settings. Its script must be Lua |
| `code/` | The map's code. `code/main.luau` plays when the map starts |
| `scenes/` | Small situations, played to see that things work. They are not in the finished map |
| `files/` | Models, icons and sounds. They go into the map as they are, under the same path |
| `mw.json` | The map's name, and the version of the core it is made for |

`require "spells/skyfall"` gives what `code/spells/skyfall.luau` returns. Every file in `code/` is
loaded when the map starts, also one that nothing requires. `main.luau` is itself a script: it can
wait, and what it makes stays.

## Scripts

Nearly everything in a map takes time and must clean up after itself. So a map is made of scripts:
plain functions that run, wait and end.

```lua
run("fire", function()
  effect("Abilities\\Spells\\Human\\FlameStrike\\FlameStrike1.mdl", spot)
  each("burning", function() return near(spot, 200) end, function(who)
    multiply(who, speed, 0.7)
    while true do
      UnitDamageTarget(boss, who, 15, false, false, ATTACK_TYPE_MAGIC, DAMAGE_TYPE_FIRE, nil)
      wait(0.5)
    end
  end)
  wait(5)
end)
```

**What a script makes or changes belongs to it and is gone when it ends**: units, effects, changed
numbers, what it listens to, and the scripts it started. After five seconds the fire is out, nobody
burns and nobody is slow, and no line had to say so.

A script ends when its function returns, when an error stops it, or with the script that started
it. The first of these surprises people: a script that starts others and returns at once ends them
too. Let it wait for them, or start them with `detach`.

| Name | |
|---|---|
| `run(name, body)` | Starts a script in the running one. The name is told in errors |
| `detach(name, body)` | Starts a script that belongs to the map and outlives the running one |
| `stop(script)` | Ends a script that `run` or `detach` gave, and all it made |
| `wait(seconds)` | Waits. The shortest wait is 0.02 seconds, one step of the core's clock |
| `waitUntil(see, every?)` | Waits until `see()` gives something, looked at every 0.1 seconds, and gives it |
| `race(body, body, ...)` | Runs them all until the first one returns, ends the others, gives its number |
| `each(name, members, body, every?)` | Runs `body(member)` for each member of a list, and ends it when the member leaves the list. An aura, a camp, a burning area |
| `during(name, holds, body, every?)` | Runs `body` while something holds, and again when it holds again |
| `atEnd(undo)` | Says what to do when the running script ends |
| `own(thing, remove)` | Keeps a thing for as long as the script lasts: `own(CreateItem(...), RemoveItem)` |
| `now()` | Seconds since the map started |

A script that `each` or `during` runs stays until its member leaves, also when its body has returned.

## Things that happen

`died(boss)` is something that can happen. Three things can be done with it, and with all others:

```lua
died(boss):on(function(d) print(d.killer) end) -- each time, for as long as the script lasts
local d = died(boss):wait()                    -- waits for it, and gives what happened
died(boss):ends()                              -- the running script ends when it happens
```

| Name | It happens when | What it gives |
|---|---|---|
| `died(unit?, by?)` | a unit dies | `unit`, `killer` |
| `hit(unit?, by?)` | a unit is about to be hurt, before armor | `target source attack amount`, `plus` and `times` |
| `wound(unit?, by?)` | armor has taken its part | `target source attack amount` |
| `hurt(unit?, by?)` | the unit has lost the life | the same, only to read |

The first argument says to whom, the second by whom: `hit(nil, hero)` is every hit the hero makes,
`died()` every death. A hit is changed in its moments. In `hit` add to `plus` and multiply `times`, in
`wound` take from `amount`. So a critical strike, a shield and a drain of life give the same result
whichever came first:

```lua
hit(nil, hero):on(function(h) h.times *= 2 end)
wound(hero):on(function(w) w.amount = math.max(0, w.amount - 30) end)
hurt(nil, hero):on(function(w) SetWidgetLife(hero, GetWidgetLife(hero) + w.amount * 0.2) end)
```

`event` makes one of your own from anything the game can tell. The function gives what happened, to
whom and by whom, or `nil` when it does not count:

```lua
local swing = event("swing", EVENT_PLAYER_UNIT_ATTACKED, function()
  return GetAttacker(), GetTriggerUnit(), GetAttacker()
end)
local chat = event("chat", function(t) TriggerRegisterPlayerChatEvent(t, Player(0), "", false) end,
  function() return GetEventPlayerChatString(), GetTriggerPlayer() end)
swing(boss):on(function(attacker) SetUnitFacing(boss, 0) end)
```

One that only your map knows of has no function, and is told with `happen(event, what, to?, by?)`:

```lua
local solved = event("solved") :: Event<string>
happen(solved, "the third door", Player(0))
```

## Numbers that change

```lua
give(boss, armor, 5)                  -- adds, for as long as the running script lasts
multiply(boss, speed, 1.4)            -- multiplies, after all that is added
local lift = give(boss, height, 0)    -- gives a function that changes it meanwhile
lift(120)
if get(boss, armor) > 10 then print("tough") end
```

Any number of scripts can change the same number, and end in any order. What the game changes itself
meanwhile, such as the armor of a new level or the speed of boots, stays.

The core has `armor`, `damage` (the base damage of the first attack), `speed`, `size`, `height`, and
two that are on or off: `paused` and `invulnerable`. They are on while any script gives `true`.

A number of your own is a small table, and can belong to anything:

```lua
local lifesteal: Stat<unit, number> = { name = "lifesteal", base = 0 }
local income: Stat<player, number> = { name = "income", base = 10 }
local mana: Stat<unit, number> = { name = "mana", base = 0,
  read = function(u) return BlzGetUnitMaxMana(u) end,
  write = function(u, value) BlzSetUnitMaxMana(u, math.floor(value)) end }
```

With `read` and `write` it is one that the game keeps.

## The world

| Name | |
|---|---|
| `at(x, y)` | A point, which is just `{ x = x, y = y }` |
| `place(where)` | The point where a unit is. All names here take a unit or a point as `where` |
| `around(where, distance, degrees)` | The point that far away in that direction |
| `distance(a, b)` | How far apart two are |
| `near(where, radius, which?)` | The living units there, or only those that `which(unit)` holds for |
| `alive(unit)` | Whether it lives. False for one that is removed |
| `spawn(type, player, where, facing?)` | Makes a unit. The type is one of yours, or a code such as `"hfoo"` |
| `effect(model, where, attach?)` | Shows a model at a point, or on a unit: `effect(fire, boss, "weapon")` |
| `glide(unit, to, seconds, arc?)` | Moves a unit there, in an arc if you give its height, and waits. Two moves add up |

Everything else is the game's own functions, all with types: `KillUnit(boss)`, `Player(0)`.

## Object data

A unit type, item or spell is one value in one file, with its numbers, its texts and its code:

```lua
return unitType {
  id = "o000", from = "ogru", name = "Iron Warden",
  hitPointsMaximumBase = 1200, defenseBase = 3, scalingValue = 1.6,
  lives = function(boss)
    waitUntil(function() return GetWidgetLife(boss) < BlzGetUnitMaxHP(boss) / 2 end)
    multiply(boss, speed, 1.4)
  end,
}
```

`id` is a code of your own and `from` the one it is a copy of. Any field of the World Editor can be
set, by its name there. The tool writes them into the map. A field with levels takes one value for
all, or a list with one for each. The others are `itemType`, `abilityType`, `buffType`,
`upgradeType`, `destructableType` and `doodadType`.

`lives` plays for each unit of the type, whoever made it and also one placed in the World Editor,
until it dies, and again when a hero comes back. An image has the looks of a unit but not its code.

A `spell` is an ability that a unit uses, with code for what it does:

```lua
return spell {
  id = "A100", name = "Skyfall", icon = "BTNStomp", hotkey = "D", button = { 2, 1 },
  target = "point", ranks = 3, range = { 700, 800, 900 }, area = 250, mana = 50, cooldown = 6,
  tip = "Leaps to a point and hurts whoever stands there.",
  cast = function(c)
    glide(c.caster, c.point, 0.5, 110)
    for _, foe in near(c.point, 250) do KillUnit(foe) end
  end,
}
```

`target` is `"none"`, `"point"` or `"unit"`. `cast` gets `caster`, `point`, `target` and `rank`, and is
a script that ends with the caster's death. Other fields of the ability go into `fields = { ... }`.

`teach(hero, skyfall, rank?)` gives a unit the spell for as long as the running script lasts, and
`cast(hero, skyfall, where?)` orders it to cast. A new spell can be used at once. New and changed
units, items and models need the game to be opened again, and `mw play` says so.

## What one player sees

```lua
show(player, { kind = "BACKDROP", x = 0.02, y = 0.08, wide = 0.2, high = 0.05, texture = back, parts = {
  { kind = "TEXT", x = 0.01, y = 0.01, wide = 0.18, high = 0.012,
    text = function() return "Life " .. math.floor(GetWidgetLife(hero)) end },
  { kind = "GLUETEXTBUTTON", from = "ScriptDialogButton", x = 0.01, y = 0.025, wide = 0.08, high = 0.02,
    text = "Heal", click = function(player) SetWidgetLife(hero, 9999) end },
} })
```

`show` shows a frame and its parts to one player, for as long as the script lasts. `kind` is any of the
game's frame types and `from` a template of the game's. `x` and `y` count right and down from the
corner of the frame around it; the screen is 0.8 by 0.6. `text`, `texture` and `hidden` are values, or
functions that are looked at every 0.1 seconds. For any other setting or event of a frame:

```lua
sees = { { set = BlzFrameSetAlpha, to = function() return GetHeroLevel(hero) * 20 end } },
hears = { { event = FRAMEEVENT_EDITBOX_ENTER, body = function(player, text, value) end } },
```

Such a function runs on that player's computer alone, so it may look at the game but not change it.
`click` and `body` run for everyone and may do anything.

| Name | |
|---|---|
| `only(player, act)` | Does something on one player's computer: moves the camera, plays a sound, writes a file |
| `ask(player, see)` | Gives everyone what `see()` returns on that player's computer, as text. `nil` if the player has left |

## Several players

In a game over the network every computer plays the whole map, and all must come to the same state.
If they don't, players are thrown out. The core refuses what usually causes it:

- `GetLocalPlayer` is not there. `show`, `only` and `ask` do what it was for, and what runs in them
  cannot change the game.
- What differs between computers, such as `os.clock()`, the camera or a handle's number, can only be
  read there. `ask` brings it to everyone.
- `pairs` and `for k, v in t` go in a fixed order: numbers first, then texts. Other keys are refused.

`mw twin` finds much of what is left. It plays the map as player 1, and again as player 2 with other
graphics and other things in memory, and compares every unit twice a second.

## Scenes

```lua
local skyfall = require "spells/skyfall"

scene("skyfall hurts whoever stands there", function()
  local hero = spawn("Hpal", Player(0), at(0, 0))
  local foe = spawn("hfoo", Player(1), at(400, 0))
  teach(hero, skyfall)
  cast(hero, skyfall, place(foe))
  wait(2)
  check("the foe is dead", not alive(foe))
end)
```

A scene plays in the real game, each from a map that has just started, without `main.luau`.
`check(what, holds, saw?)` says what must hold, and tells what it saw if it doesn't. An error in any
script fails the scene, unless the scene takes it with `errors()`, which gives those so far.

## What the core has taken over

There is one way to do each thing. These functions are refused in a map, with what to use instead:

| Refused | Use |
|---|---|
| Timers, `TriggerSleepAction` | `wait`, `each`, `now` |
| Triggers, conditions, filters, `ExecuteFunc` | `event` and the four that happen |
| `CreateUnit` and its like | `spawn` |
| `SetUnitMoveSpeed`, `BlzSetUnitArmor`, `BlzSetUnitBaseDamage`, `SetUnitScale`, `SetUnitFlyHeight`, `PauseUnit`, `BlzPauseUnitEx`, `SetUnitInvulnerable` | `give`, `multiply` |
| `BlzSetEventDamage` | `hit`, `wound` |
| `GetLocalPlayer`, `BlzSendSyncData`, `BlzCreateFrame` and its like | `show`, `only`, `ask` |
| Blizzard.j's functions, most of them ending in `BJ` | the game's own, which they call |
| `coroutine`, `next`, `load` | `run`, `pairs`, `require` |

## Good to know

- Numbers have 32 bits. A whole number from a sum with fractions shows as `5.0`: use `math.floor`.
- An error ends its script and what it made. The others go on.
- A loop that never waits is stopped after a moment, with an error that names its line.
- `wait` cannot be used in what `near`, `waitUntil`, `each` and `during` look with.
- A game that is saved and loaded goes on where it was, scripts and frames too.
- Saving a file starts the map over: its units, items and trees are put back as the World Editor
  placed them. Work on minute twenty with a scene that sets it up.
- Not there yet: autocast spells, and a unit that turns into another type keeps its first code.
