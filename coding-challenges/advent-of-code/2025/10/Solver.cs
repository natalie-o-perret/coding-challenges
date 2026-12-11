using System.Text.RegularExpressions;

public static class Solver
{
    const string Sample = "[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}\n[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}\n[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}";
    record Machine(long[] Lights, long[][] Buttons, long[] Target);
    static Machine Parse(string line)
    {
        var tokens = line.Split((char[])null, StringSplitOptions.RemoveEmptyEntries);
        if (tokens.Length < 3 || !Regex.IsMatch(tokens[0], "^\\[[.#]+\\]$")) throw new FormatException("invalid diagram");
        var lights = tokens[0][1..^1].Select(c => c == '#' ? 1L : 0L).ToArray();
        if (lights.Length > 60 || tokens.Length - 2 > 20) throw new FormatException("expected 1..60 lights and 1..20 buttons");
        var buttons = tokens[1..^1].Select(token =>
        {
            if (!Regex.IsMatch(token, "^\\([0-9]+(,[0-9]+)*\\)$")) throw new FormatException("invalid button");
            var indexes = token[1..^1].Split(',').Select(long.Parse).ToArray();
            if (indexes.Any(i => i >= lights.Length) || indexes.Distinct().Count() != indexes.Length) throw new FormatException("invalid indexes");
            return Enumerable.Range(0, lights.Length).Select(i => indexes.Contains(i) ? 1L : 0L).ToArray();
        }).ToArray();
        if (!Regex.IsMatch(tokens[^1], "^\\{[0-9]+(,[0-9]+)*\\}$")) throw new FormatException("invalid joltage");
        var target = tokens[^1][1..^1].Split(',').Select(long.Parse).ToArray();
        if (target.Length != lights.Length || target.Any(t => t > 1_000_000_000)) throw new FormatException("joltage dimensions or bounds");
        return new(lights, buttons, target);
    }
    static string Key(long[] state) => string.Join(',', state);
    static string Parity(long[] state) => string.Join(',', state.Select(v => v % 2));
    static long Minimum(Machine machine, bool joltage)
    {
        // shortcut: subsets are exponential in buttons, use another exact search above 20.
        var zero = new long[machine.Lights.Length];
        var states = new Dictionary<string, (long[] State, long Cost)> { [Key(zero)] = (zero, 0) };
        foreach (var button in machine.Buttons)
            foreach (var (state, cost) in states.Values.ToArray())
            {
                var next = state.Zip(button, (a, b) => a + b).ToArray();
                var key = Key(next);
                if (!states.TryGetValue(key, out var old) || cost + 1 < old.Cost) states[key] = (next, cost + 1);
            }
        var groups = states.Values.GroupBy(p => Parity(p.State)).ToDictionary(g => g.Key, g => g.ToArray());
        if (!joltage) return groups.TryGetValue(Key(machine.Lights), out var choices) ? choices.Min(p => p.Cost) : -1;
        var memo = new Dictionary<string, long>();
        long Search(long[] target)
        {
            if (target.All(v => v == 0)) return 0;
            var key = Key(target);
            if (memo.TryGetValue(key, out var cached)) return cached;
            long best = -1;
            if (groups.TryGetValue(Parity(target), out var options))
                foreach (var (state, cost) in options)
                {
                    if (state.Where((s, i) => s > target[i]).Any()) continue;
                    var rest = Search(target.Zip(state, (t, s) => (t - s) / 2).ToArray());
                    if (rest < 0) continue;
                    long candidate = checked(cost + 2 * rest);
                    if (best < 0 || candidate < best) best = candidate;
                }
            memo[key] = best;
            return best;
        }
        return Search(machine.Target);
    }
    public static long Solve(string source, bool joltage)
    {
        var lines = source.Trim().Split('\n');
        if (lines.Length > 10000) throw new FormatException("machine count bound");
        long total = 0;
        foreach (var line in lines)
        {
            long result = Minimum(Parse(line), joltage);
            if (result < 0) throw new InvalidOperationException("infeasible machine");
            total = checked(total + result);
        }
        return total;
    }
    public static void SelfTest()
    {
        if (Solve(Sample, false) != 7 || Solve(Sample, true) != 33 ||
            Solve("[##] (0) (1) (0,1) {1000000000,1000000000}", true) != 1000000000 ||
            Solve("[.] (0) (0) {0}", true) != 0 || Minimum(Parse("[##] (0,1) {1,2}"), true) != -1 ||
            Minimum(Parse("[.#] (0) {0,0}"), false) != -1 || Solve("[#] (0) (0) (0) {7}", true) != 7)
            throw new Exception("button assertion failed");
    }
}
