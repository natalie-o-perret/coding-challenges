using System.Numerics;

public static class Solver
{
    public static (HashSet<BigInteger>, HashSet<int>) Parse(string text)
    {
        var lines = text.Trim().Split('\n').Select(s => s.Trim()).ToArray();
        if (lines.Length == 0 || !lines[0].StartsWith("initial state: ")) throw new FormatException("Missing initial state");
        var initial = lines[0][15..];
        bool Valid(string s) => s.All(c => c == '.' || c == '#');
        if (initial.Length == 0 || !Valid(initial)) throw new FormatException("Invalid initial state");
        var rules = new HashSet<int>(); var seen = new HashSet<int>();
        foreach (var line in lines.Skip(1).Where(s => s.Length > 0))
        {
            if (line.Length != 10 || line.Substring(5, 4) != " => " || !Valid(line[..5] + line[9])) throw new FormatException("Invalid rule");
            var mask = line[..5].Aggregate(0, (n, c) => n * 2 + (c == '#' ? 1 : 0));
            if (!seen.Add(mask)) throw new FormatException("Duplicate rule");
            if (line[9] == '#') rules.Add(mask);
        }
        if (rules.Contains(0)) throw new FormatException("Infinite plant background");
        return (initial.Select((c, i) => (c, i)).Where(p => p.c == '#').Select(p => new BigInteger(p.i)).ToHashSet(), rules);
    }
    public static BigInteger Grow(HashSet<BigInteger> initial, HashSet<int> rules, long target)
    {
        var state = new HashSet<BigInteger>(initial);
        var seen = new Dictionary<string, (long, BigInteger)>();
        long generation = 0;
        while (generation < target && state.Count > 0)
        {
            var origin = state.Min();
            var shape = string.Join(",", state.Order().Select(x => x - origin));
            if (seen.TryGetValue(shape, out var old))
            {
                var count = (target - generation) / (generation - old.Item1);
                if (count > 0)
                {
                    state = state.Select(x => x + count * (origin - old.Item2)).ToHashSet();
                    generation += count * (generation - old.Item1);
                    seen.Clear(); continue;
                }
            }
            seen[shape] = (generation, origin);
            var next = new HashSet<BigInteger>();
            for (var i = state.Min() - 2; i <= state.Max() + 2; i++)
            {
                var mask = 0;
                for (int d = -2; d <= 2; d++) mask = mask * 2 + (state.Contains(i + d) ? 1 : 0);
                if (rules.Contains(mask)) next.Add(i);
            }
            state = next; generation++;
        }
        return state.Aggregate(BigInteger.Zero, (a, b) => a + b);
    }
    public static void Checks()
    {
        if (Grow(new() { 0 }, new() { 2, 4, 6 }, 20) != -10 || Grow(new() { 0 }, new() { 2, 4, 6 }, 50000000000) != -25000000000) throw new Exception("Period two assertion");
        if (Grow(new() { 0 }, new() { 8 }, 50000000000) != 50000000000 || Grow(new() { 0 }, new() { 2 }, 50000000000) != -50000000000 || Grow(new() { 0 }, new(), 20) != 0) throw new Exception("Cycle assertion");
    }
}
