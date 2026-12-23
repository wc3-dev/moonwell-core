# Moonwell core

A small core for Warcraft III maps, and a tool that plays your changes while the game runs.

```lua
each(function() return near(campfire, 300) end):run("warm", function(who)
  give(who, armor, 3)
  effect("Abilities\\Spells\\Human\\InnerFire\\InnerFireTarget.mdl", who, "overhead")
end)
```

Whoever comes near the campfire gets three armor and a glow, and loses both on leaving. A map is
made of such scripts: what one makes or changes belongs to it and is gone when it ends.

- Save a file, and the open game plays it: in about 0.2 seconds, or up to 0.5 in a very large map.
- A mistake is told with its file and line before it is played.
- Scenes play small situations in the real game and say what does not hold.
- What makes players of a network game drift apart is refused, and `mw twin` looks for the rest.

**[The manual](manual.md)** is all there is to read.

## Start

It needs Windows, Warcraft III: Reforged 3.0.1, the .NET 10 SDK and Node.js.

```
dotnet build tool -c Release
tool\bin\Release\net10.0\mw new mymap
cd mymap
..\tool\bin\Release\net10.0\mw play
```

## What is in the core

It holds what these six promises rest on, and what nearly every map needs beside them:

1. What a script makes or changes goes when the script ends.
2. Whatever happens can be waited for, and ends what it should.
3. Changes to one number or one hit add up, in any order.
4. A place is a point, a unit or a region, and who is near it is a list.
5. A unit type, an item or a spell is one value with its numbers, its texts and its code.
6. All computers in a network game stay alike.

A name is here for one of two reasons. Without it a promise would have a hole. Or nearly every map
needs it, the game does it badly, and it can be finished: what it does follows from what it means,
and not from how one map wants to look or play. Panels, missiles, leaps and stuns fail the last of
these, so they are code of a map, written with the core's names and the game's.

What one map needs is no reason to change the core. It changes when it is wrong, or when the game
does. The tests hold it to 45 names and 750 lines of code, and these numbers only go down.

## What is where

| | |
|---|---|
| `core/` | What a map uses, in Luau |
| `tool/` | `mw`, in C#, with its parts that run in the game in `tool/lua/` |
| `new/` | The map that `mw new` makes |
| `testmap/`, `testsave/` | Maps whose scenes check the core in the game: `mw scene` in each |
| `tests/` | What is checked without the game: `dotnet test tests` |
