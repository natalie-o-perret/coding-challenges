using System.Diagnostics;
using System.Numerics;

static BigInteger? Solve(string source)
{
    var values = source.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Select(BigInteger.Parse).ToArray();
    if (values.Length == 0) throw new FormatException("empty frequency list");
    var prefixes = new BigInteger[values.Length];
    BigInteger total = 0;
    for (int i = 0; i < values.Length; i++) { prefixes[i] = total; total += values[i]; }
    if (total == 0)
    {
        var seen = new HashSet<BigInteger> { 0 };
        BigInteger frequency = 0;
        foreach (var value in values) { frequency += value; if (!seen.Add(frequency)) return frequency; }
    }
    var direction = total.Sign;
    var step = BigInteger.Abs(total);
    // Only neighbouring prefix levels in a residue can give the earliest repeat.
    var rows = prefixes.Select((p, i) => (Residue: ((p * direction % step) + step) % step, Value: p * direction, Index: i)).OrderBy(r => r.Residue).ThenBy(r => r.Value).ThenBy(r => r.Index);
    (BigInteger Residue, BigInteger Value, int Index)? previous = null;
    BigInteger? bestTime = null, answer = null;
    foreach (var row in rows)
    {
        if (previous is { } old && old.Residue == row.Residue)
        {
            var time = row.Value == old.Value ? row.Index : (row.Value - old.Value) / step * values.Length + old.Index;
            if (bestTime is null || time < bestTime) { bestTime = time; answer = row.Value * direction; }
            if (row.Value == old.Value) continue;
        }
        previous = row;
    }
    return answer;
}

Debug.Assert(Solve("+1\n-2\n+3\n+1") == 2);
Debug.Assert(Solve("+3\n+3\n+4\n-2\n-4") == 10);
Debug.Assert(Solve("-3\n-3\n-4\n+2\n+4") == -10);
Debug.Assert(Solve("+1\n-1") == 0);
Debug.Assert(Solve("+1000000000\n-999999999") == 1000000000);
Debug.Assert(Solve("-1000000000\n+999999999") == -1000000000);
Debug.Assert(Solve("+1") is null);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt")) ?? throw new InvalidOperationException("frequency never repeats")}");
