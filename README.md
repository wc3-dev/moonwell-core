# Moonwell core

A small core for Warcraft III maps, and a tool that plays your changes while the game runs.

```lua
each(function() return wounded end):run("bleeds", function(who)
  give(who, armor, -3)
  own(AddSpecialEffectTarget(BLOOD, who, "chest"), DestroyEffect)
  while true do
    wait(1)
    SetWidgetLife(who, GetWidgetLife(who) - 5)
  end
end)
```

Whoever is in the list `wounded` bleeds, and is as before when he leaves it. A map is made of such
scripts: what one makes or changes belongs to it and is gone when it ends.

- Save a file, and the open game plays it: in about 0.2 seconds, or up to 0.5 in a very large map.
- A mistake is told with its file and line before it is played.
- Scenes play small situations in the real game and say what does not hold.
- What makes players of a network game drift apart is refused, and `mw twin` looks for the rest.

**[The manual](manual.md)** is all there is to read.

## Start

It needs Windows, Warcraft III: Reforged 3.0.1, the .NET 10 SDK and Node.js.

```
git clone https://github.com/wc3-dev/moonwell-core
cd moonwell-core
dotnet build tool -c Release
tool\bin\Release\net10.0\mw new mymap
cd mymap
..\tool\bin\Release\net10.0\mw play
```

## What is in the core

**How code lives in the game.** A script starts, waits, hears what happens, changes things together
with other scripts, and takes everything back when it ends. That is one whole: each part of it needs
the others, and the tool can put new code into a running game only because all of it is there.

| | |
|---|---|
| Scripts and time | `run detach stop atEnd own`, `wait waitUntil now`, `race each during` |
| What happens | `event happen` |
| What scripts change together | `give multiply get refresh` |
| What one computer does alone | `only ask` |
| What the map holds before it plays | `object finished` |

**The things in the game are not in it**: units, places, combat, spells, items, panels, movement.
Each is a module, a folder of code that a map brings in by its name. The core knows none of them,
and they are written with its words and the game's own functions, as your map is. The first seven
are in [moonwell-modules](https://github.com/wc3-dev/moonwell-modules).

So one question says where something belongs: is it a way for code to live, or a thing in the game?
The tests hold the core to these 21 names and to 550 lines of code.

## What is where

| | |
|---|---|
| `core/` | What a map uses, in Luau |
| `tool/` | `mw`, in C#, with its parts that run in the game in `tool/lua/` |
| `new/` | The map that `mw new` makes |
| `testmap/`, `testsave/` | Maps whose scenes check the core in the game: `mw scene` in each |
| `tests/` | What is checked without the game: `dotnet test tests` |
