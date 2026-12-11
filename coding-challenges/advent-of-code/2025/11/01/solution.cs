using System.Diagnostics;
using System.Numerics;
using System.Text.RegularExpressions;

static BigInteger Solve(string source, bool required = false)
{
    var graph = new Dictionary<string, string[]>();
    foreach (var raw in source.Split('\n', StringSplitOptions.RemoveEmptyEntries))
    {
        if (string.IsNullOrWhiteSpace(raw)) continue;
        var fields = raw.TrimEnd('\r').Split(':');
        if (fields.Length != 2 || !Regex.IsMatch(fields[0], "^[a-z]+$"))
            throw new FormatException("invalid device");
        var neighbours = fields[1].Split(' ', StringSplitOptions.RemoveEmptyEntries);
        if (neighbours.Any(name => !Regex.IsMatch(name, "^[a-z]+$")))
            throw new FormatException("invalid output");
        graph.Add(fields[0], neighbours);
    }
    var memo = new Dictionary<(string, int), BigInteger>();
    var visiting = new HashSet<(string, int)>();
    BigInteger Paths(string node, int seen)
    {
        seen |= node == "dac" ? 1 : node == "fft" ? 2 : 0;
        if (node == "out") return !required || seen == 3 ? BigInteger.One : BigInteger.Zero;
        var state = (node, seen);
        if (memo.TryGetValue(state, out var cached)) return cached;
        if (!visiting.Add(state)) throw new FormatException("cyclic device graph");
        BigInteger total = 0;
        foreach (var child in graph.GetValueOrDefault(node, [])) total += Paths(child, seen);
        visiting.Remove(state);
        memo[state] = total;
        return total;
    }
    return Paths(required ? "svr" : "you", 0);
}

Debug.Assert(Solve("you: a b\na: out\nb: out\n") == 2);
Debug.Assert(Solve("svr: dac\ndac: fft\nfft: out\n", true) == 1);
Debug.Assert(Solve("svr: fft\nfft: dac\ndac: out\n", true) == 1);
Debug.Assert(Solve("svr: fft\nfft: out\n", true) == 0);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
