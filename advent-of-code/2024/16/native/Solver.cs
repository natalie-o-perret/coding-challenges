public static class Solver
{
    public static long Solve(string source, bool tiles)
    {
        var rows = source.TrimEnd('\r', '\n').Split('\n').Select(r => r.TrimEnd('\r')).ToArray();
        if (rows[0].Length == 0 || rows.Any(r => r.Length != rows[0].Length || r.Any(c => !"#.SE".Contains(c)))) throw new ArgumentException("Invalid maze");
        var cells = new HashSet<(int x, int y)>(); var starts = new List<(int, int)>(); var ends = new List<(int, int)>();
        for (int y = 0; y < rows.Length; y++) for (int x = 0; x < rows[y].Length; x++)
        { char c = rows[y][x]; if (c != '#') cells.Add((x, y)); if (c == 'S') starts.Add((x, y)); if (c == 'E') ends.Add((x, y)); }
        if (starts.Count != 1 || ends.Count != 1) throw new ArgumentException("Expected one start and end");
        var directions = new[] { (1, 0), (0, 1), (-1, 0), (0, -1) };
        Dictionary<(int x, int y, int d), long> Distances(IEnumerable<(int x, int y, int d)> seeds, bool reverse)
        {
            var dist = new Dictionary<(int x, int y, int d), long>(); var queue = new PriorityQueue<(int x, int y, int d), long>();
            foreach (var state in seeds) { dist[state] = 0; queue.Enqueue(state, 0); }
            while (queue.TryDequeue(out var state, out long score))
            {
                if (dist[state] != score) continue;
                var (x, y, d) = state; var (dx, dy) = directions[d]; int sign = reverse ? -1 : 1;
                foreach (var (next, cost) in new[] { ((x, y, (d + 1) % 4), 1000), ((x, y, (d + 3) % 4), 1000), ((x + sign * dx, y + sign * dy, d), 1) })
                    if (cells.Contains((next.Item1, next.Item2)) && (!dist.TryGetValue(next, out long n) || score + cost < n))
                    { dist[next] = score + cost; queue.Enqueue(next, score + cost); }
            }
            return dist;
        }
        var (sx, sy) = starts[0]; var (ex, ey) = ends[0];
        var forward = Distances(new[] { (sx, sy, 0) }, false);
        long[] reachable = Enumerable.Range(0, 4).Where(d => forward.ContainsKey((ex, ey, d))).Select(d => forward[(ex, ey, d)]).ToArray();
        if (reachable.Length == 0) throw new ArgumentException("No route");
        long best = reachable.Min();
        if (!tiles) return best;
        var backward = Distances(Enumerable.Range(0, 4).Select(d => (ex, ey, d)), true);
        return forward.Where(p => backward.TryGetValue(p.Key, out long n) && p.Value + n == best).Select(p => (p.Key.x, p.Key.y)).Distinct().LongCount();
    }
}
