namespace Mw;

/// <summary>Compares what two games say of their state, each half second of the same map.</summary>
public sealed class Twin
{
    private readonly List<string[]> _first = [];

    /// <summary>What the first player's computer answered to <c>ask</c>.</summary>
    public List<string> Answers { get; } = [];

    /// <summary>Whether the second game plays now.</summary>
    public bool Second { get; set; }

    /// <summary>How many states of the second game were compared.</summary>
    public int Looks { get; private set; }

    /// <summary>Where the two games part, or null.</summary>
    public string? Differs { get; private set; }

    /// <summary>Takes a line of the map's. Says no if it is not about this.</summary>
    public bool Hears(string line)
    {
        if (line.StartsWith("answer ")) Answers.Add(line[7..].Replace('\u0001', '\n'));
        else if (!line.StartsWith("state ")) return false;
        else if (!Second) _first.Add(line[6..].Split(';'));
        else if (Differs == null && Looks < _first.Count)
        {
            Compare(_first[Looks++], line[6..].Split(';'));
        }

        return true;
    }

    private void Compare(string[] one, string[] two)
    {
        if (one.SequenceEqual(two)) return;
        var told = new List<string> { $"the two games differ at {one[0]} s:" };
        for (var i = 0; i < Math.Max(one.Length, two.Length) && told.Count < 10; i++)
        {
            var a = one.ElementAtOrDefault(i) ?? "nothing";
            var b = two.ElementAtOrDefault(i) ?? "nothing";
            if (a != b) told.Add($"  player 1's: {a}\n  player 2's: {b}");
        }

        Differs = string.Join('\n', told);
    }
}
