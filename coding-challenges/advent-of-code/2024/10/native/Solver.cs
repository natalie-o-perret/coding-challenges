public static class Solver
{
    public static long Solve(string source, bool ratings)
    {
        string[] rows = source.TrimEnd('\r', '\n').Split('\n').Select(r => r.TrimEnd('\r')).ToArray();
        if (rows[0].Length == 0 || rows.Any(r => r.Length != rows[0].Length || r.Any(c => c < '0' || c > '9'))) throw new ArgumentException("Invalid height map");
        var grid = new Dictionary<(int x, int y), int>();
        for (int y = 0; y < rows.Length; y++) for (int x = 0; x < rows[0].Length; x++) grid[(x, y)] = rows[y][x] - '0';
        var ends = new Dictionary<(int, int), HashSet<(int, int)>>();
        var paths = new Dictionary<(int, int), long>();
        for (int h = 9; h >= 0; h--) foreach (var (p, value) in grid)
        {
            if (value != h) continue;
            var e = new HashSet<(int, int)>();
            long n = 0;
            if (h == 9) { e.Add(p); n = 1; }
            else foreach (var q in new[] { (p.x + 1, p.y), (p.x - 1, p.y), (p.x, p.y + 1), (p.x, p.y - 1) })
                if (grid.TryGetValue(q, out int v) && v == h + 1) { e.UnionWith(ends[q]); n += paths[q]; }
            ends[p] = e; paths[p] = n;
        }
        return grid.Where(p => p.Value == 0).Sum(p => ratings ? paths[p.Key] : ends[p.Key].Count);
    }
}
