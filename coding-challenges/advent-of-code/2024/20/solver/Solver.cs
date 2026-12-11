public static class Solver
{
    public static long Solve(string text, int radius, int saving)
    {
        var rows = text.Trim().Replace("\r", "").Split('\n'); int h = rows.Length, w = rows[0].Length;
        if (rows.Any(r => r.Length != w || r.Any(c => !"#.SE".Contains(c)))) throw new FormatException("Invalid grid");
        int Endpoint(char c) { var v = Enumerable.Range(0, h * w).Where(p => rows[p / w][p % w] == c).ToArray(); if (v.Length != 1) throw new FormatException("Invalid endpoint"); return v[0]; }
        int[] Distances(int start)
        {
            var d = Enumerable.Repeat(-1, h * w).ToArray(); d[start] = 0; var q = new Queue<int>(); q.Enqueue(start);
            while (q.TryDequeue(out var p)) { foreach (var (dx, dy) in new[] { (1, 0), (-1, 0), (0, 1), (0, -1) }) { int x = p % w + dx, y = p / w + dy; if (x >= 0 && y >= 0 && x < w && y < h) { int v = y * w + x; if (rows[y][x] != '#' && d[v] < 0) { d[v] = d[p] + 1; q.Enqueue(v); } } } }
            return d;
        }
        int start = Endpoint('S'), end = Endpoint('E'); var ds = Distances(start); var de = Distances(end); if (ds[end] < 0) throw new Exception("No route"); long count = 0;
        for (int p = 0; p < h * w; p++)
        {
            if (ds[p] < 0) continue; for (int dx = -radius; dx <= radius; dx++) for (int dy = -(radius - Math.Abs(dx)); dy <= radius - Math.Abs(dx); dy++)
            {
                int x = p % w + dx, y = p / w + dy; if (dx == 0 && dy == 0 || x < 0 || y < 0 || x >= w || y >= h) continue; int e = de[y * w + x]; if (e >= 0 && ds[end] - ds[p] - Math.Abs(dx) - Math.Abs(dy) - e >= saving) count++;
            }
        }
        return count;
    }
}
