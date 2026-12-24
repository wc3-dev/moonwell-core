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
}
