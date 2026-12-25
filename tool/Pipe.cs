using System.Collections.Concurrent;
using System.IO.Pipes;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

namespace Mw;

/// <summary>What another terminal asks of the game that <c>mw play</c> holds open.</summary>
public sealed class Request(string[] asked, StreamWriter to, Task left)
{
    public string[] Asked => asked;
    public ManualResetEventSlim Done { get; } = new();

    /// <summary>Whether the terminal that asked is there no more.</summary>
    public bool Gone => left.IsCompleted;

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

    // Each map has a pipe of its own, so nobody asks a game that plays another one.
    private static string Name(string folder) => "mw-" + Convert.ToHexString(
        SHA256.HashData(Encoding.UTF8.GetBytes(folder.ToLowerInvariant())))[..16];

    /// <summary>Takes requests about the map in a folder from now on.</summary>
    public static ConcurrentQueue<Request> Serve(string folder)
    {
        var name = Name(folder);
        var requests = new ConcurrentQueue<Request>();
        new Thread(() =>
        {
            while (true)
            {
                try
                {
                    using var pipe = new NamedPipeServerStream(name, PipeDirection.InOut, 1,
                        PipeTransmissionMode.Byte, PipeOptions.Asynchronous);
                    pipe.WaitForConnection();
                    using var reader = new StreamReader(pipe, leaveOpen: true);
                    var asked = JsonSerializer.Deserialize<string[]>(reader.ReadLine() ?? "null");
                    if (asked == null) continue;
                    // it says no more, so reading on ends when it goes
                    var request = new Request(
                        asked, new StreamWriter(pipe, leaveOpen: true), reader.ReadLineAsync());
                    requests.Enqueue(request);
                    request.Done.Wait();
                    pipe.WaitForPipeDrain();
                }
                catch (Exception)
                {
                    Thread.Sleep(10); // whoever asked has gone, or was none of the tool's
                }
            }
        }) { IsBackground = true }.Start();
        return requests;
    }

    /// <summary>Whether <c>mw play</c> holds a game open on this map.</summary>
    public static bool Open(string folder)
    {
        // The pipes are listed, since to ask for this one would join it. After each request it is
        // gone for a moment.
        for (var i = 0; i < 10; i++, Thread.Sleep(5))
        {
            if (Directory.EnumerateFiles(@"\\.\pipe\", Name(folder)).Any()) return true;
        }

        return false;
    }

    /// <summary>Asks the open game for something. Says whether that went well.</summary>
    public static bool Ask(string folder, string[] asked, Action<string> say)
    {
        using var pipe = new NamedPipeClientStream(".", Name(folder), PipeDirection.InOut);
        try
        {
            pipe.Connect(60000); // it does one thing at a time
        }
        catch (TimeoutException)
        {
            throw new Problem("the open game is busy with something else");
        }

        var writer = new StreamWriter(pipe) { AutoFlush = true };
        writer.WriteLine(JsonSerializer.Serialize(asked));
        var reader = new StreamReader(pipe);
        while (reader.ReadLine() is { } line)
        {
            if (line is Well or Wrong) return line == Well;
            say(line);
        }

        return asked[0] == "stop" ? true : throw new Problem("the open game has closed");
    }
}
