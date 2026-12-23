using System.Collections.Concurrent;
using System.IO.Pipes;
using System.Text.Json;

namespace Mw;

/// <summary>What another terminal asks of the game that <c>mw play</c> holds open.</summary>
public sealed class Request(string folder, string[] asked, StreamWriter to)
{
    public string Folder => folder;
    public string[] Asked => asked;
    public ManualResetEventSlim Done { get; } = new();

    public void Say(string line)
    {
        try
        {
            foreach (var part in line.Split('\n')) to.WriteLine(part);
            to.Flush();
        }
        catch (IOException)
        {
            // whoever asked has gone
        }
    }

    public void Finish(bool well)
    {
        Say(well ? Pipe.Well : Pipe.Wrong);
        Done.Set();
    }
}

/// <summary>Joins the terminals: one holds the open game, the others ask it for things.</summary>
public static class Pipe
{
    // the last line of an answer
    public const string Well = "\u0004 well", Wrong = "\u0004 wrong";
    private const string Name = "mw";

    private sealed record Message(string Folder, string[] Asked);

    /// <summary>Takes requests from now on.</summary>
    public static ConcurrentQueue<Request> Serve()
    {
        var requests = new ConcurrentQueue<Request>();
        new Thread(() =>
        {
            while (true)
            {
                try
                {
                    using var pipe = new NamedPipeServerStream(Name, PipeDirection.InOut, 1);
                    pipe.WaitForConnection();
                    using var reader = new StreamReader(pipe, leaveOpen: true);
                    var message = JsonSerializer.Deserialize<Message>(reader.ReadLine() ?? "null");
                    if (message == null) continue;
                    var to = new StreamWriter(pipe, leaveOpen: true);
                    var request = new Request(message.Folder, message.Asked, to);
                    requests.Enqueue(request);
                    request.Done.Wait();
                    pipe.WaitForPipeDrain();
                }
                catch (IOException)
                {
                    // whoever asked has gone
                }
            }
        }) { IsBackground = true }.Start();
        return requests;
    }

    /// <summary>Whether a game is open that takes requests.</summary>
    public static bool Open => File.Exists(@"\\.\pipe\" + Name);

    /// <summary>Asks the open game for something. Says whether that went well.</summary>
    public static bool Ask(string folder, string[] asked, Action<string> say)
    {
        using var pipe = new NamedPipeClientStream(".", Name, PipeDirection.InOut);
        try
        {
            pipe.Connect(60000); // it does one thing at a time
        }
        catch (TimeoutException)
        {
            throw new Problem("the open game is busy with something else");
        }

        var writer = new StreamWriter(pipe) { AutoFlush = true };
        writer.WriteLine(JsonSerializer.Serialize(new Message(folder, asked)));
        var reader = new StreamReader(pipe);
        while (reader.ReadLine() is { } line)
        {
            if (line is Well or Wrong) return line == Well;
            say(line);
        }

        return asked[0] == "stop";
    }
}
