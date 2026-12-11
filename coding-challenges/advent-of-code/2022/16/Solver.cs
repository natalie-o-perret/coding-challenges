using System.Text.RegularExpressions;
using System.Numerics;
namespace AoC2022;

public static class Day16
{
    public static int Solve(string input, int part)
    {
        var nodes = input.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(l => Regex.Match(l.Trim(), @"^Valve ([A-Z]+) has flow rate=(\d+); tunnels? leads? to valves? (.+)$")).Select(m => m.Success ? (name: m.Groups[1].Value, rate: int.Parse(m.Groups[2].Value), edges: m.Groups[3].Value.Split(", ")) : throw new FormatException()).ToDictionary(n => n.name);
        var valves = nodes.Values.Where(n => n.rate > 0).OrderBy(n => n.name).ToArray();
        int n = valves.Length;
        var dist = new int[n + 1, n];
        for (int i = 0; i <= n; i++)
        {
            string start = i == n ? "AA" : valves[i].name;
            var q = new Queue<(string, int)>(); q.Enqueue((start, 0)); var seen = new HashSet<string> { start };
            var dd = new Dictionary<string, int>();
            while (q.TryDequeue(out var p)) { dd[p.Item1] = p.Item2; foreach (var e in nodes[p.Item1].edges) if (seen.Add(e)) q.Enqueue((e, p.Item2 + 1)); }
            for (int j = 0; j < n; j++) dist[i, j] = dd.GetValueOrDefault(valves[j].name, 1000000);
        }
        var best = new Dictionary<BigInteger, int>(); var cache = new Dictionary<(int, int, BigInteger), int>();
        void Visit(int pos, int time, BigInteger mask, int score)
        {
            var key = (pos, time, mask);
            if (cache.TryGetValue(key, out int old) && old >= score) return;
            cache[key] = score; best[mask] = Math.Max(best.GetValueOrDefault(mask), score);
            for (int j = 0; j < n; j++) if ((mask & (BigInteger.One << j)) == 0)
            {
                int left = time - dist[pos, j] - 1;
                if (left > 0) Visit(j, left, mask | (BigInteger.One << j), score + left * valves[j].rate);
            }
        }
        Visit(n, part == 1 ? 30 : 26, 0, 0);
        if (part == 1) return best.Values.Max();
        if (n <= 22)
        {
            var subset = new int[1 << n];
            foreach (var p in best) subset[(int)p.Key] = p.Value;
            for (int bit = 0; bit < n; bit++) for (int mask = 0; mask < subset.Length; mask++) if ((mask & (1 << bit)) != 0) subset[mask] = Math.Max(subset[mask], subset[mask ^ (1 << bit)]);
            return best.Max(p => p.Value + subset[(subset.Length - 1) ^ (int)p.Key]);
        }
        var ordered = best.OrderByDescending(p => p.Value).ToArray(); int answer = 0;
        for (int i = 0; i < ordered.Length && ordered[i].Value * 2 > answer; i++)
            for (int j = i; j < ordered.Length && ordered[i].Value + ordered[j].Value > answer; j++)
                if ((ordered[i].Key & ordered[j].Key) == 0) { answer = ordered[i].Value + ordered[j].Value; break; }
        return answer;
    }
}
