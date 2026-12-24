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
        var hash = SHA256.HashData(Encoding.UTF8.GetBytes(folder.ToLowerInvariant()));
        var name = "mw-" + Convert.ToHexString(hash)[..16];
        using (var pipe = new NamedPipeClientStream(".", name, PipeDirection.InOut))
        {
            pipe.Connect(2000);
            pipe.Write(Encoding.UTF8.GetBytes(line));
        }

        var well = false;
        var asks = new Thread(() => well = Pipe.Ask(folder, ["do"], _ => { }));
        asks.Start();
        Request? request = null;
        Assert.True(SpinWait.SpinUntil(() => requests.TryDequeue(out request), 5000));
        request!.Finish(true);
        asks.Join();
        Assert.True(well);
        Assert.Empty(requests);
    }
}
