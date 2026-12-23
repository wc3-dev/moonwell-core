# Moonwell core: the manual

A small core for Warcraft III maps, and a tool, `mw`, that plays your changes while the game runs.
A map is written in Luau, which is Lua with types, for Warcraft III: Reforged 3.0.1.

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

`require "spells/storm"` gives what `code/spells/storm.luau` returns. All files in `code/` are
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
| `own(thing, remove)` | The same for anything the game makes: `own(CreateItem(...), RemoveItem)` |
| `now()` | Seconds since the map started |

`each` looks at its list every 0.1 seconds, or as often as `every` says. Who comes into it gets a
script, which ends when they leave, not when its function returns: an aura, a camp, a burning area.
`during` does so with one thing that holds or not, such as a boss below half his life. `race` with
one body runs that and waits for it: a wave, a round. It gives 0 if errors ended all.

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
```

One that only your map knows of has no function: `local solved = event("solved") :: Event<string>`.
`happen(solved, "the third door", player)` tells it: what, then to whom and by whom if that matters.

## Numbers that change

```lua
give(boss, armor, 5)                  -- adds, for as long as the running script lasts
multiply(boss, speed, 1.4)            -- multiplies, after all that is added
local rage = give(boss, damage, 0)    -- gives a function that changes it meanwhile
rage(20)
if get(boss, armor) > 10 then print("tough") end -- what it is now, with all changes
```

Any number of scripts can change one number, and end in any order. What the game changes itself,
such as armor by a new level, stays. A `detach`ed script that waits for ever changes it for good.

The core has the seven that most code fights over: `armor`, `damage` (without its dice), `speed`,
`attackSpeed` (1 is usual, 1.5 half as fast again), and three that are on while any script gives
`true`: `paused`, `invulnerable` and `hidden`.

A number of your own is a small table, and can belong to anything. With `write` it is one that the
game keeps, and with `read` one that the game changes by itself too. Write it in one file and
`require` it: two with the same name are refused.

```lua
local income: Stat<player, number> = { name = "income", base = 10 }
local mana: Stat<unit, number> = { name = "mana", base = 0, read = BlzGetUnitMaxMana,
  write = function(u, value) BlzSetUnitMaxMana(u, math.floor(value)) end }
```

## Places

| Name | |
|---|---|
| `at(x, y)` | A point, which is just `{ x = x, y = y }` |
| `place(where)` | The point where something is: the middle of a region |
| `distance(where, where)` | How far apart two are: to a region it is the way to its edge |
| `near(where, radius, which?)` | A list of the living units there, or of some, by `which(unit)` |
| `alive(unit)` | Whether it lives. False for one that is removed |
| `spawn(type, player, where, facing?)` | Makes a unit that is there as long as the script |
| `effect(model, where, attach?)` | Shows a model at a place, or on a unit: `"weapon"` |

Each `where` is a point, a unit, an item, or a region: one from `Rect(-200, -200, 200, 200)`, or one
that you drew in the World Editor. If you called it `Camp` there, it is `gg_rct_Camp` here:

```lua
each(function() return near(gg_rct_Camp, 0) end):run("in the camp", function(who)
  atEnd(function() print(GetUnitName(who), "has left") end)
end)
```

`spawn` takes one of your types, or a code such as `"hfoo"`. All else is the game's own functions,
as `IssuePointOrder(boss, "attack", 0, 0)`. They know a type by a number: `FourCC("hfoo")`.

## Object data

A `unitType`, `itemType` or `spell` is one value: numbers, texts and code. It is not in `main.luau`:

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
Editor. Any field there can be set, by its name: `tool/data/fields.txt` lists them. One with levels
takes a value for all of them, or a list. So it is with `abilityType`, `buffType`, `upgradeType`,
`destructableType` and `doodadType`.

`lives` plays for each unit of the type, also one placed in the World Editor, and again when a hero
comes back. It ends when the unit dies or turns into another type, not when it returns. So plays
`carried = function(unit, item)` of an `itemType`, while a unit has the item. An image plays none.

A `spell` is an ability with code for what it does:

```lua
return spell {
  id = "A100", name = "Firestorm", icon = "BTNFire", hotkey = "D", button = { 2, 1 },
  target = "point", ranks = 3, range = { 700, 800, 900 }, area = 250, mana = 50, cooldown = 6,
  tip = "Burns whoever stands there.",
  cast = function(c)
    effect("Abilities\\Spells\\Human\\FlameStrike\\FlameStrike1.mdl", c.point)
    wait(0.5)
    for _, foe in near(c.point, 250) do KillUnit(foe) end
  end,
}
```

It needs `id`, `name`, `target` (`"none"`, `"point"` or `"unit"`) and `cast`, a script that also
ends with the caster's death: what is to outlast it, start with `detach`. It gets `caster`, `point`
and `rank`, and `target` if the spell is one on a unit. Other fields go into `fields = {}`.

`teach(hero, storm, rank?)` gives a unit the spell, an `abilityType`, or one of the game's by its
code, for as long as the script lasts. The game knows a spell by its order: `IssuePointOrder(hero,
storm.order, 400, 0)` has it cast. An item casts it with `abilities = storm.id`. A new or changed
spell can be used at once. Units, items and models need the game opened again: `mw play` says so.

## One player

| Name | |
|---|---|
| `only(player, act)` | Acts on one computer: the camera, a sound, a text, a file |
| `ask(player, see)` | Waits for the text that `see()` gives there, and gives it to everyone |

Both run on that computer alone, so they can look at the game, not change it. `ask` gives `nil` if
nobody is there. A text that follows a hero's life, for one player:

```lua
local screen = BlzGetOriginFrame(ORIGIN_FRAME_GAME_UI, 0)
local life = BlzGetFrameByName("life", 0) or BlzCreateFrameByType("TEXT", "life", screen, "", 0)
BlzFrameSetAbsPoint(life, FRAMEPOINT_TOPLEFT, 0.05, 0.5)
own(life, function() BlzFrameSetVisible(life, false) end)
while true do
  only(player, function()
    BlzFrameSetText(life, "Life " .. GetWidgetLife(hero))
    BlzFrameSetVisible(life, true)
  end)
  wait(0.1)
end
```

Every computer must make a frame, and `only` says what each sees of it. To destroy one can crash the
game, and so can two with one tooltip: hide it, and find it by its name, as this does after a save.
A saved game that is loaded has lost its frames.

## Several players

In a game over the network every computer plays the whole map, and all must come to the same state,
or players are thrown out. The core refuses what usually causes it:

- `GetLocalPlayer` is not there. `only` and `ask` do what it was for.
- What differs between computers, such as `os.clock()` or the camera, can only be read there.
- `pairs` and `for k, v in t` go in a fixed order: numbers, then texts. Other keys are refused.

`mw twin` finds much of what is left. It plays the map as player 1, and as player 2 with other
graphics and other things in memory, and compares all units and items twice a second.

## Scenes

```lua
scene("firestorm burns whoever stands there", function()
  local hero, foe = spawn("Hpal", Player(0), at(0, 0)), spawn("hfoo", Player(1), at(400, 0))
  teach(hero, storm)
  IssuePointOrder(hero, storm.order, 400, 0)
  wait(2)
  check("the foe is dead", not alive(foe))
end)
```

Each scene plays in a map that has just started, without `main.luau`, and can `require` the others.
`check(what, holds, saw?)` says what must hold, and tells what it saw if it doesn't. Orders take
time: a Paladin casts half a second after his. An error fails a scene that does not take it with
`errors()`.

## Good to know

- Timers, triggers, `CreateUnit` and the like are refused, and you are told what to use instead.
- The game's table of damage counts: `ATTACK_TYPE_MAGIC` does double to a footman and half to a
  hero. `ATTACK_TYPE_CHAOS` with `DAMAGE_TYPE_UNIVERSAL` takes just the life that you say.
- The checker tells what it is sure of. That is more where a type is written: `function(who: unit)`.
- Numbers have 32 bits. A whole number from a sum with fractions shows as `5.0`: use `math.floor`.
- An error ends its script and what that made. The others go on. A loop that never waits is stopped.
  A game that is saved and loaded goes on where it was, scripts too.
- Each save of a file starts the map over. Work on minute twenty with a scene that sets it up.
- A `spell` can't cast itself (autocast). Copy one of the game's that does, by `abilityType`.
