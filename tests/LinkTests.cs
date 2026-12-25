using System.Text;
using MirrorImaged.Lua;
using Mw.Code;
using Mw.Game;
using Xunit;

namespace Mw.Tests;

/// <summary>
/// The tool and the map's part of it talk through files, as in the game: it writes what is
/// preloaded as the game does, and reads a file of the tool's as the game reads one.
/// </summary>
public sealed class LinkTests : IDisposable
{
    private const string Game = """
        beats = {}
        function TimerStart(_, seconds, _, act) if seconds == 0.05 then beats[1] = act end end
        function TriggerRegisterGameEvent(t) t.loads = true end
        function CreateTrigger() return {} end
        function TriggerAddAction(t, act) if t.loads then loads = act end end
        function PreloadGenStart() held = "" end
        function Preload(text) held = held .. '\tcall Preload( "' .. text .. '" )\n' end
        function PreloadGenEnd(name) write(name, (held:gsub(".", function(c)
          return string.format("%02x", c:byte()) end))) end
        function BlzGetAbilityTooltip() return tooltip or "Tool tip missing!" end
        function Preloader(name) tooltip = read(name) or tooltip end
        """;

    private readonly string _folder = Directory.CreateTempSubdirectory("mw-link-").FullName;
    private readonly LuaState _state = new();
    private readonly Link _link;

    public LinkTests()
    {
        _link = new Link(Path.Combine(_folder, "mw"));
        _link.Clean();
        _state["nothing"] = new LuaHandle("handle", 1, 1, false);
        _state.Run(Objects.Empty(Repository.Names.Natives), "natives");
        _state.Register("write", a =>
        {
            var held = Encoding.Latin1.GetString(Convert.FromHexString((string)a[1]!));
            File.WriteAllText(Where(a[0]), "function PreloadFiles takes nothing returns nothing\n\n"
                + "\tcall PreloadStart()\n" + held.Replace("\\", "\\\\")
                + "\tcall PreloadEnd( 0.0 )\n\nendfunction\n\n", Encoding.Latin1);
            return [];
        });
        _state.Register("read", a =>
        {
            if (!File.Exists(Where(a[0]))) return [null];
            var line = File.ReadLines(Where(a[0])).First(l => l.Contains("BlzSetAbilityTooltip"));
            var text = new StringBuilder();
            var at = line.IndexOf('"') + 1;
            for (; line[at] != '"'; at++)
            {
                if (line[at] != '\\') text.Append(line[at]);
                else text.Append(line[++at] == 'n' ? '\n' : line[at]);
            }

            Assert.Equal("\", 0)", line[at..]);
            return [text.ToString()];
        });
        var files = Repository.Files("core", ".luau").Concat(Repository.Files("tool/lua", ".luau")
            .Select(f => (Name: f.Name.Replace("tool/lua/", "tool/"), f.Text)))
            .Append(("code/main.luau", ""));
        var table = files.Select(f => $"['{f.Item1}'] = "
            + Build.Quote(Luau.Read(f.Item1, f.Item2, f.Item1 == "code/main.luau").Lua));
        var natives = new[] { "changes", "own", "private" }
            .Select(k => $"{k} = '{Repository.Names.Lists[k]}'");
        _state.Run($$"""
            mw = { files = { {{string.Join(", ", table)}} }, natives = { {{string.Join(", ",
                natives)}} } }
            {{Game}}
            for _, name in ipairs { "loops", "boot", "scenes", "twin", "link" } do
              load(mw.files["tool/" .. name .. ".luau"], "=tool/" .. name .. ".luau")(mw)
            end
            mw.start()
            """, "game");
    }

    private string Where(object? name) => Path.Combine(_folder, ((string)name!).Replace('\\', '/'));

    // Lets the game go on for some beats, and gives what the tool hears.
    private List<string> Hear(int beats = 1)
    {
        _state.Run($"for _ = 1, {beats} do beats[1]() end", "beat");
        return _link.Hear();
    }

    private void Opens()
    {
        _state.Run("beats[1]()", "beat");
        Assert.True(_link.Opened());
        Assert.Empty(_link.Hear());
    }

    [Fact]
    public void AQuestionIsAnswered()
    {
        Opens();
        var id = _link.Ask("mw.play(ID)");
        Assert.Equal([$"\u0001{id} plays"], Hear());
        id = _link.Ask("mw.run(ID, 'return 1 + 1, \"a\"')");
        Assert.Equal([$"\u0001{id} OK 2\ta"], Hear());
        id = _link.Ask("mw.run(ID, 'error(\"no\", 0)')");
        Assert.Contains($"\u0001{id} stopped", Hear());
        id = _link.Ask("error('no', 0)");
        Assert.Equal([$"\u0001{id} ERROR no"], Hear());
        id = _link.Ask("this is not Lua");
        Assert.Contains("link:1:", Assert.Single(Hear()));
        id = _link.Ask("mw.run(ID, 'this is not Lua')");
        Assert.StartsWith($"\u0001{id} ERROR ", Assert.Single(Hear()));
    }

    // Whoever has asked may go before the code is over: then that ends too.
    [Fact]
    public void CodeThatWaitsCanBeEnded()
    {
        Opens();
        _link.Ask("mw.play(ID)");
        Hear();
        var id = _link.Ask("mw.run(ID, 'atEnd(function() print(\"ends\") end) wait(99)')");
        Assert.Empty(Hear(50));
        var quit = _link.Ask("mw.quit(ID)");
        Assert.Equal(["ends", $"\u0001{id} stopped", $"\u0001{quit} "], Hear());
        quit = _link.Ask("mw.quit(ID)"); // it may have ended by itself
        Assert.Equal([$"\u0001{quit} "], Hear());
    }

    // Whatever is in a text, it comes as it was: also what looks like the tool's own.
    [Theory]
    [InlineData("one\\ntwo")]
    [InlineData("a \\\\ b \\\\n ~n ~~ ~m \\\"quoted\\\" // ) %d")]
    [InlineData("\u00e5\u00e4\u00f6 \u20ac \ud83c\udf19")]
    [InlineData("\" )\\ncall Preload( \"")]
    public void ATextComesAsItIs(string text)
    {
        var whole = text.Replace("\\n", "\n").Replace("\\\\", "\\").Replace("\\\"", "\"");
        Opens();
        foreach (var times in new[] { 1, 150 })
        {
            var long_ = string.Concat(Enumerable.Repeat(whole, times));
            var id = _link.Ask($"mw.answer(ID, {Build.Quote(long_)})");
            Assert.Equal([$"\u0001{id} {long_.Replace('\n', '\u0001')}"], Hear());
            _link.Ask($"mw.tell({Build.Quote(long_)})");
            Assert.Equal(long_.Split('\n'), Hear());
        }
    }

    // What the map prints is never taken for the tool's.
    [Theory]
    [InlineData("open")]
    [InlineData("=1 yes")]
    [InlineData(".")]
    [InlineData("state 1;2")]
    public void APrintIsAPrint(string text)
    {
        Opens();
        _link.Ask($"mw.map.names.print({Build.Quote(text)})");
        Assert.Equal([text], Hear());
        Assert.False(_link.Opened());
    }

    [Fact]
    public void AnErrorInAStepStopsNothing()
    {
        Opens();
        _link.Ask("function mw.step() error('no', 0) end");
        Assert.Contains("ERROR no", Hear(2).Select(l => l[^8..]));
        var id = _link.Ask("mw.answer(ID, 'here')");
        Assert.Contains($"\u0001{id} here", Hear());
    }

    [Fact]
    public void TheMapShowsThatItGoesOn()
    {
        Opens();
        Assert.Equal(["\u0001"], Hear(100));
    }

    // A loaded game has the numbers of when it was saved: both sides go on with new ones.
    [Fact]
    public void ALoadedGameGoesOn()
    {
        Opens();
        _state.Run("os.time = function() return 5000 end", "time");
        var lost = _link.Ask("mw.answer(ID, 'never')");
        _state.Run("loads()", "loads");
        Assert.Equal(["loaded"], Hear());
        Assert.True(_link.Loaded);
        Assert.True(_link.Lost(lost));
        var id = _link.Ask("mw.answer(ID, 'here')");
        Assert.False(_link.Lost(id));
        Assert.Equal([$"\u0001{id} here"], Hear());
    }

    public void Dispose()
    {
        _state.Dispose();
        Directory.Delete(_folder, true);
    }
}
