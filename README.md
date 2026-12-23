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

There are no ready-made features here. The core is what they can be built on, and it stays small:
at most 60 names, 800 lines of code and a manual of 300 lines, which the tests check.

**[The manual](manual.md)** is all there is to read.

## Start

It needs Windows, Warcraft III: Reforged 3.0.1, the .NET 10 SDK and Node.js.

```
dotnet build tool -c Release
tool\bin\Release\net10.0\mw new mymap
cd mymap
..\tool\bin\Release\net10.0\mw play
```

## What is where

| | |
|---|---|
| `core/` | What a map uses, in Luau |
| `tool/` | `mw`, in C#, with its parts that run in the game in `tool/lua/` |
| `new/` | The map that `mw new` makes |
| `testmap/`, `testsave/` | Maps whose scenes check the core in the game: `mw scene` in each |
| `tests/` | What is checked without the game: `dotnet test tests` |
