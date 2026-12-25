using System.Collections.Concurrent;
using System.IO.Pipes;
using System.Security.Cryptography;
using System.Text;
using Xunit;

namespace Mw.Tests;

/// <summary>How the terminals find the game that `mw play` holds open.</summary>
public sealed class PipeTests
{
    [Fact]
    public void AnOpenGameIsFoundEachTime()
    {
        var folder = Path.Combine(Path.GetTempPath(), "mw-pipe-" + Guid.NewGuid());
        Assert.False(Pipe.Open(folder));
        var (requests, done) = (Pipe.Serve(folder), false);
        var game = new Thread(() =>
        {
            for (; !done; Thread.Sleep(1))
            {
                if (requests.TryDequeue(out var request)) request.Finish(request.Asked[0] == "do");
            }
        });
        game.Start();
        try
        {
            Assert.True(SpinWait.SpinUntil(() => Pipe.Open(folder), 2000));
            for (var i = 0; i < 300; i++)
            {
                // as the program does: it looks, and looks again before it asks
                Assert.True(Pipe.Open(folder) && Pipe.Open(folder), $"not open at request {i}");
                Assert.True(Pipe.Ask(folder, ["do"], _ => { }));
            }
        }
        finally
        {
            done = true;
        }
    }

    // A game that closes while it is asked for something has not done it.
    [Fact]
    public async Task AGameThatClosesIsTold()
    {
        var folder = Path.Combine(Path.GetTempPath(), "mw-pipe-" + Guid.NewGuid());
        var requests = Pipe.Serve(folder);
        foreach (var (asked, told) in new[]
            { ("do", "the open game has closed"), ("stop", (string?)null) })
        {
            var asks = Task.Run(
                () => Record.Exception(() => Assert.True(Pipe.Ask(folder, [asked], _ => { }))));
            Next(requests).Done.Set();
            Assert.Equal(told, (await asks)?.Message);
        }
    }

    // Whoever has asked may be gone before the game has answered.
    [Fact]
    public void WhoHasGoneIsKnown()
    {
        var folder = Path.Combine(Path.GetTempPath(), "mw-pipe-" + Guid.NewGuid());
        var requests = Pipe.Serve(folder);
        using var pipe = Join(folder);
        pipe.Write("[\"do\"]\n"u8);
        var request = Next(requests);
        _ = Task.Run(() => request.Say("still here")); // while the other end may say more
        Assert.Equal("still here", new StreamReader(pipe).ReadLine());
        Assert.False(request.Gone);
        pipe.Dispose();
        Assert.True(SpinWait.SpinUntil(() => request.Gone, 2000));
        request.Finish(true);
        Assert.True(SpinWait.SpinUntil(() => Pipe.Open(folder), 2000));
    }

    private static Request Next(ConcurrentQueue<Request> requests)
    {
        Request? request = null;
        Assert.True(SpinWait.SpinUntil(() => requests.TryDequeue(out request), 5000));
        return request!;
    }

    private static NamedPipeClientStream Join(string folder)
    {
        var hash = SHA256.HashData(Encoding.UTF8.GetBytes(folder.ToLowerInvariant()));
        var name = "mw-" + Convert.ToHexString(hash)[..16];
        var pipe = new NamedPipeClientStream(".", name, PipeDirection.InOut);
        pipe.Connect(2000);
        return pipe;
    }

    // Any program may write to a pipe, and that costs nobody the open game.
    [Theory]
    [InlineData("this is no JSON\n")]
    [InlineData("null\n")]
    [InlineData("[1]\n")]
    [InlineData("")]
    public void ALineThatIsNotTheToolsIsPassedOver(string line)
    {
        var folder = Path.Combine(Path.GetTempPath(), "mw-pipe-" + Guid.NewGuid());
        var requests = Pipe.Serve(folder);
        using (var pipe = Join(folder)) pipe.Write(Encoding.UTF8.GetBytes(line));
        var well = false;
        var asks = new Thread(() => well = Pipe.Ask(folder, ["do"], _ => { }));
        asks.Start();
        Next(requests).Finish(true);
        asks.Join();
        Assert.True(well);
        Assert.Empty(requests);
    }
}
