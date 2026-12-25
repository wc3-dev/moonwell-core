using System.Diagnostics;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Mw.Code;

public sealed record Definition(string Names, string Text);

/// <summary>A file by the name that `require` knows it by, and the names that it can use.</summary>
public sealed record Module(
    [property: JsonPropertyName("module")] string Name, string Text, string Names);

/// <summary>What the checker says of a part of a file. Code: which of its messages it is.</summary>
public sealed record Found(
    string Module, int Line, int Column, int EndLine, int EndColumn, string Message, int Code);

/// <summary>
/// Luau's own type checker. It is a WebAssembly program that Node runs, and stays open, since
/// starting it takes a second and a check then takes a few milliseconds.
/// </summary>
public sealed class Checker : IDisposable
{
    private sealed record Question(
        IEnumerable<Definition> Define, IEnumerable<Module> Set, IEnumerable<string> Drop,
        IEnumerable<string> Check);

    private sealed record Answer(List<Found>? Problems, string? Error);

    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    private readonly Process _node;
    private Task<List<Found>> _last = Task.FromResult<List<Found>>([]);

    public Checker(string folder)
    {
        var start = new ProcessStartInfo("node", [Path.Combine(folder, "checker", "check.mjs")])
        {
            RedirectStandardInput = true, RedirectStandardOutput = true, CreateNoWindow = true,
            StandardInputEncoding = new UTF8Encoding(false), StandardOutputEncoding = Encoding.UTF8,
        };
        try
        {
            _node = Process.Start(start)!;
        }
        catch (System.ComponentModel.Win32Exception)
        {
            throw new Problem("the type checker needs Node, from https://nodejs.org");
        }
    }

    /// <summary>Whether it is gone, whatever ended it.</summary>
    public bool Ended => _node.HasExited;

    /// <summary>
    /// Takes names, and files that are new or gone, and checks some files. It answers one question
    /// after the other.
    /// </summary>
    public Task<List<Found>> Check(
        IEnumerable<string> check, IEnumerable<Module>? set = null,
        IEnumerable<string>? drop = null, IEnumerable<Definition>? define = null)
    {
        var question = new Question(define ?? [], set ?? [], drop ?? [], check);
        _node.StandardInput.WriteLine(JsonSerializer.Serialize(question, Json));
        return _last = Next(_last);
    }

    private async Task<List<Found>> Next(Task last)
    {
        await last.ConfigureAwait(ConfigureAwaitOptions.SuppressThrowing);
        var line = await _node.StandardOutput.ReadLineAsync()
            ?? throw new Problem("the type checker ended");
        var answer = JsonSerializer.Deserialize<Answer>(line, Json)!;
        return answer.Problems ?? throw new Problem($"the type checker: {answer.Error}");
    }

    public void Dispose()
    {
        _node.Kill();
        _node.Dispose();
    }
}
