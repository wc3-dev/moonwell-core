using System.Diagnostics;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Mw.Code;

public sealed record Definition(string Names, string Text);

public sealed record Module([property: JsonPropertyName("module")] string Name, string Text, string Names);

public sealed record Found(string Module, int Line, int Column, string Message);

/// <summary>
/// Luau's own type checker. It is a WebAssembly program that Node runs, and stays open, since
/// starting it takes a second and a check then takes a few milliseconds.
/// </summary>
public sealed class Checker : IDisposable
{
    private sealed record Question(
        IEnumerable<Definition>? Define, IEnumerable<Module>? Set, IEnumerable<string>? Drop, IEnumerable<string>? Check);

    private sealed record Answer(List<Found>? Problems, string? Error);

    private static readonly JsonSerializerOptions Json =
        new(JsonSerializerDefaults.Web) { DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull };

    private readonly Process _node;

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
            throw new InvalidOperationException("the type checker needs Node, from https://nodejs.org");
        }
    }

    /// <summary>Tells it the names that files can use, and the files that are new, and checks some.</summary>
    public List<Found> Check(
        IEnumerable<string> check, IEnumerable<Module>? set = null, IEnumerable<string>? drop = null,
        IEnumerable<Definition>? define = null)
    {
        _node.StandardInput.WriteLine(JsonSerializer.Serialize(new Question(define, set, drop, check), Json));
        _node.StandardInput.Flush();
        var line = _node.StandardOutput.ReadLine() ?? throw new InvalidOperationException("the type checker ended");
        var answer = JsonSerializer.Deserialize<Answer>(line, Json)!;
        return answer.Problems ?? throw new InvalidOperationException($"the type checker: {answer.Error}");
    }

    public void Dispose()
    {
        _node.StandardInput.Close();
        if (!_node.WaitForExit(2000)) _node.Kill();
        _node.Dispose();
    }
}
