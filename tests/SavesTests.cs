using Xunit;

namespace Mw.Tests;

/// <summary>What the tool sees of the saves in a map's folder.</summary>
public sealed class SavesTests : IDisposable
{
    private readonly Project _map = Repository.Map(("code/main.luau", "print(1)"));

    public void Dispose() => Directory.Delete(_map.Folder, true);

    private static string[] Seen(Saves saves)
    {
        for (var i = 0; i < 200; i++)
        {
            if (saves.Next(out _, out var other)) return other;
            Thread.Sleep(10);
        }

        return ["nothing was seen"];
    }

    [Fact]
    public void ASavedFileIsSeen()
    {
        using var saves = new Saves(_map);
        Assert.False(saves.Next(out _, out _));
        File.WriteAllText(Path.Combine(_map.Folder, "code/main.luau"), "print(2)");
        Assert.Equal([], Seen(saves));
    }

    [Fact]
    public void AFolderThatComesLaterIsWatchedToo()
    {
        using var saves = new Saves(_map);
        var folder = Path.Combine(_map.Folder, "files");
        Directory.CreateDirectory(folder);
        Assert.Equal(["files/"], Seen(saves));
        File.WriteAllText(Path.Combine(folder, "a.mdl"), "model");
        Assert.Equal(["files/a.mdl"], Seen(saves));
        // and one that goes and comes again, as when another branch is checked out
        Directory.Delete(folder, true);
        Seen(saves);
        Directory.CreateDirectory(folder);
        Seen(saves);
        File.WriteAllText(Path.Combine(folder, "b.mdl"), "model");
        Assert.Contains("files/b.mdl", Seen(saves));
    }

    // Another folder that mw.json names from now on is watched, once the file is read again.
    [Fact]
    public void WhatMwJsonNamesAnewIsWatched()
    {
        using var saves = new Saves(_map);
        var folder = Path.Combine(_map.Folder, "elsewhere/mine");
        Directory.CreateDirectory(folder);
        Seen(saves);
        Repository.Change(_map, "modules", "elsewhere");
        Assert.Equal([], Seen(saves));
        _map.Read();
        Seen(saves);
        File.WriteAllText(Path.Combine(folder, "init.luau"), "return 5");
        Assert.Equal([], Seen(saves));
        Repository.Change(_map, "modules", "."); // beside mw.json
        _map.Read();
        Seen(saves);
        File.WriteAllText(Path.Combine(_map.Folder, "elsewhere/init.luau"), "return 6");
        Assert.Equal([], Seen(saves));
    }
}
