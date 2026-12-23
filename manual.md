# Moonwell core: the manual

A small core for Warcraft III maps, and a tool, `mw`, that plays your changes while the game runs.
A map is written in Luau, which is Lua with types. The game is Warcraft III: Reforged 3.0.1.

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
| `mw do "<code>"` | Runs code in the open game and prints what it returns |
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
| `scenes/` | Small situations that are played to see that things work |
| `files/` | Models, icons and sounds, under the path that they get in the map |
| `mw.json` | The map's name, and the version of the core that it is made for |

`require "spells/skyfall"` gives what `code/spells/skyfall.luau` returns. All files in `code/` are
loaded before `main.luau` plays, also one that nothing requires. `main.luau` is itself a script: it
can wait, and what it makes stays.

## Scripts

Nearly everything in a map takes time and must clean up after itself. So a map is made of scripts:
plain functions that run, wait and end.

```lua
run("fire", function()
  effect("Abilities\\Spells\\Human\\FlameStrike\\FlameStrike1.mdl", spot)
  each(function() return near(spot, 200) end):run("burning", function(who)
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

A script ends when its function returns, when an error stops it, or with the script that started it.
The first of these surprises people: a script that starts others and returns at once ends them too.
Let it wait for them, or start them with `detach`.

| Name | |
|---|---|
| `run(name, body)` | Starts a script in the running one, which goes on at once. Gives the script |
| `detach(name, body)` | The same, but it belongs to the map and outlives the running one |
| `stop(script)` | Ends a script. `script.over` tells if it has ended |
| `wait(seconds)` | Waits. The shortest wait is 0.02 seconds. `wait(math.huge)` is for ever |
| `waitUntil(see, every?)` | Waits until `see()` gives something, and gives it |
| `race(body, body, ...)` | Runs them until the first returns, ends the rest, gives its number |
| `each(members, every?):run(name, body)` | Runs `body(member)` for each member of a list |
| `during(holds, every?):run(name, body)` | Runs `body()` while `holds()` is true |
| `atEnd(undo)` | Says what to do when the running script ends |
| `own(thing, remove)` | The same for anything else you make: `own(CreateItem(...), RemoveItem)` |
| `now()` | Seconds since the map started |

`each` looks at its list every 0.1 seconds, or as often as `every` says. Who comes into it gets a
script of their own, one each time they come, which ends when they leave: an aura, a camp, a burning
area. `during` does the same with one thing that holds or not, such as a boss below half his life.
`race` with one body runs that and waits for it: a wave, a round. It gives 0 if errors ended all.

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
| `hit(unit?, by?)` | a unit is about to be hurt | `target source attack amount plus times` |
| `wound(unit?, by?)` | armor has taken its part of `amount` | `target source attack amount` |
| `hurt(unit?, by?)` | the unit has lost `amount` life | the same, only to read |

The first argument says to whom, the second by whom: `hit(nil, hero)` is every hit the hero makes,
`died()` every death. For `wait` and `ends`, a unit that is dead or removed already has died.
`attack` is true for an attack and false for what a spell or your code does.

A hit is changed in its moments: in `hit` add to `plus` and multiply `times`, in `wound` take from
`amount`. So a critical strike, a shield and a drain of life do the same whichever came first:

```lua
hit(nil, hero):on(function(h) h.times *= 2 end)
wound(hero):on(function(w) w.amount = math.max(0, w.amount - 30) end)
hurt(nil, hero):on(function(w) SetWidgetLife(hero, GetWidgetLife(hero) + w.amount * 0.2) end)
```

`event` makes one of your own from anything the game can tell. Its function gives what happened,
which `on` and `wait` pass on, then to whom and by whom if that matters. `nil` does not count:

```lua
local swing = event("swing", EVENT_PLAYER_UNIT_ATTACKED, function()
  return GetAttacker(), GetTriggerUnit(), GetAttacker()
end)
local chat = event("chat", function(t) TriggerRegisterPlayerChatEvent(t, Player(0), "", false) end,
  function() return GetEventPlayerChatString(), GetTriggerPlayer() end)
swing(boss):on(function(attacker) SetUnitFacing(boss, 0) end)
```

One that only your map knows of has no function: `local solved = event("solved") :: Event<string>`.
`happen(solved, "the third door", player)` tells it: what, then to whom and by whom if that matters.

## Numbers that change

```lua
give(boss, armor, 5)                  -- adds, for as long as the running script lasts
multiply(boss, speed, 1.4)            -- multiplies, after all that is added
local lift = give(boss, height, 0)    -- gives a function that changes it meanwhile
lift(120)
if get(boss, armor) > 10 then print("tough") end -- what it is now, with all changes
```

Any number of scripts can change the same number, and end in any order. What the game changes itself
meanwhile, such as the armor of a new level or the speed of boots, stays. To change something for
good, `detach` a script that waits for ever.

The core has `armor`, `damage` (the first attack's, without its dice), `speed`, `size` (1 is usual),
`height`, and two that are on while any script gives `true`: `paused` and `invulnerable`.

A number of your own is a small table, and can belong to anything. With `read` and `write` it is one
that the game keeps:

```lua
local income: Stat<player, number> = { name = "income", base = 10 }
local mana: Stat<unit, number> = { name = "mana", base = 0, read = BlzGetUnitMaxMana,
  write = function(u, value) BlzSetUnitMaxMana(u, math.floor(value)) end }
```

## The world

| Name | |
|---|---|
| `at(x, y)` | A point, which is just `{ x = x, y = y }` |
| `place(where)` | The point where a unit is. Each `where` here is a unit or a point |
| `around(where, distance, degrees)` | The point that far away in that direction: 90 is up |
| `distance(a, b)` | How far apart two are |
| `near(where, radius, which?)` | A list of the living units there, or of some, by `which(unit)` |
| `alive(unit)` | Whether it lives. False for one that is removed |
| `spawn(type, player, where, facing?)` | Makes a unit that is there as long as the script |
| `effect(model, where, attach?)` | Shows a model at a point, or on a unit: `"weapon"` |
| `glide(unit, to, seconds, arc?)` | Moves a unit there, in an arc of that height, and waits |

The type of `spawn` is one of yours, or a code such as `"hfoo"`. Two moves at once add up. All else
is the game's own functions, with their types: `KillUnit(boss)`, `Player(0)`. They know a type by a
number: `FourCC("hfoo")`, `FourCC(ring.id)`.

## Object data

A `unitType`, `itemType` or `spell` is one value, with its numbers, its texts and its code. It is in
a file of its own, or in any but `main.luau`:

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

`id` is a code of your own and `from` the one it is a copy of: Ctrl+D shows codes in the World
Editor. Any field there can be set, by its name. One with levels takes a value for all of them, or a
list. So it is with `abilityType`, `buffType`, `upgradeType`, `destructableType` and `doodadType`.

`lives` plays for each unit of the type, also one placed in the World Editor, until it dies, and
again when a hero comes back. What it drops is for `atEnd`. The `carried = function(unit, item)` of
an `itemType` plays like that for a unit while it has the item. An image plays no code.

A `spell` is an ability with code for what it does:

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

It needs `id`, `name`, `target` and `cast`. `target` is `"none"`, `"point"` or `"unit"`. `cast` is a
script that ends with the caster's death. It gets `caster`, `point` and `rank`, and `target` if the
spell is one on a unit. Other fields of the ability go into `fields = {}`.

`teach(hero, skyfall, rank?)` gives a unit the spell for as long as the running script lasts, and
`cast(hero, skyfall, where?)` orders it to cast, on a unit or at a point. An item casts it with
`abilities = skyfall.id`. A new or changed spell can be used at once. Units, items and models need
the game to be opened again, and `mw play` says so.

## What one player sees

```lua
show(player, { x = 0.05, y = 0.08, wide = 0.2, high = 0.05, texture = back, parts = {
  { kind = "TEXT", x = 0.01, y = 0.01, wide = 0.18, high = 0.012,
    text = function() return "Life " .. math.floor(GetWidgetLife(hero)) end },
  { kind = "GLUETEXTBUTTON", from = "ScriptDialogButton", x = 0.01, y = 0.025, wide = 0.08,
    high = 0.02, text = "Heal", click = function(player) SetWidgetLife(hero, 9999) end },
} })
```

`show` shows a frame and its parts to one player while the script lasts. Any field can be left out.
`kind` is any of the game's frame types, `from` a template of the game's. `x` and `y` count right
and down from the top left of the frame around it, or with `point = FRAMEPOINT_BOTTOMRIGHT` from
there. Around the outermost is the window, 0.6 high and 0.8 wide or more. `scale` and `hidden` go
for the parts too, and a later part is over an earlier one. `tip` is a frame that is there while the
mouse is on this one, if that is a text or a button. `text`, `texture` and `hidden` are values, or
functions that are looked at every 0.1 seconds. Other settings and events:

```lua
sees = { { set = BlzFrameSetAlpha, to = function() return GetHeroLevel(hero) * 20 end } },
hears = { { event = FRAMEEVENT_EDITBOX_ENTER, body = function(player, text, value) end } },
```

What is looked at runs on that player's computer alone, so it may look at the game but not change
it. `click` and `body` are scripts that run for everyone. The game's own interface covers yours. In
the window's middle, `{ set = BlzFrameSetParent, to = BlzGetOriginFrame(ORIGIN_FRAME_GAME_UI, 0) }`
puts the outermost frame over it.

| Name | |
|---|---|
| `only(player, act)` | Acts on one computer: the camera, a sound, a file |
| `ask(player, see)` | Gives everyone the text that `see()` gives there. `nil` if nobody is there |

## Several players

In a game over the network every computer plays the whole map, and all must come to the same state,
or players are thrown out. The core refuses what usually causes it:

- `GetLocalPlayer` is not there. `show`, `only` and `ask` do what it was for.
- What differs between computers, such as `os.clock()` or the camera, can only be read there.
- `pairs` and `for k, v in t` go in a fixed order: numbers, then texts. Other keys are refused.

`mw twin` finds much of what is left. It plays the map as player 1, and as player 2 with other
graphics and other things in memory, and compares all units and items twice a second.

## Scenes

```lua
scene("skyfall hurts whoever stands there", function()
  local hero, foe = spawn("Hpal", Player(0), at(0, 0)), spawn("hfoo", Player(1), at(400, 0))
  teach(hero, skyfall)
  cast(hero, skyfall, place(foe))
  wait(2)
  check("the foe is dead", not alive(foe))
end)
```

Each scene plays in a map that has just started, without `main.luau`. `check(what, holds, saw?)`
says what must hold, and tells what it saw if it doesn't. Orders take time: a Paladin casts half a
second after `cast`. An error fails the scene, unless it takes it with `errors()`, a list of them.

## Good to know

- Timers, triggers, `CreateUnit` and the like are refused, and you are told what to use instead.
- The game's table of damage counts: `ATTACK_TYPE_MAGIC` does double to a footman and half to a
  hero. `ATTACK_TYPE_CHAOS` with `DAMAGE_TYPE_UNIVERSAL` takes just the life that you say.
- A mistake that the checker is sure of is told and not played. It is sure of more where a type is
  written: `local kills: {[unit]: number} = {}`, `function(who: unit)`.
- Numbers have 32 bits. A whole number from a sum with fractions shows as `5.0`: use `math.floor`.
- An error ends its script and what that made. The others go on. A loop that never waits is stopped.
- A game that is saved and loaded goes on where it was, scripts and frames too.
- Each save of a file starts the map over. Work on minute twenty with a scene that sets it up.
- Not there yet: autocast spells, and a unit that turns into another type keeps its first code.
