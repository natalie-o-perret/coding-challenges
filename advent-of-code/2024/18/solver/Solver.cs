public static class Solver
{
    public static int Distance((int x, int y)[] points, int n, int prefix)
    {
        var blocked = new bool[n * n]; foreach (var (x, y) in points[..prefix]) blocked[y * n + x] = true;
        if (blocked[0] || blocked[^1]) return -1; var d = Enumerable.Repeat(-1, n * n).ToArray(); d[0] = 0; var q = new Queue<int>(); q.Enqueue(0);
        while (q.TryDequeue(out var p)) { if (p == n * n - 1) return d[p]; foreach (var (dx, dy) in new[] { (1, 0), (-1, 0), (0, 1), (0, -1) }) { int x = p % n + dx, y = p / n + dy; if (x >= 0 && y >= 0 && x < n && y < n) { int v = y * n + x; if (!blocked[v] && d[v] < 0) { d[v] = d[p] + 1; q.Enqueue(v); } } } }
        return -1;
    }
    public static string Solve(string text, int part, int n, int prefix)
    {
        var points = text.Trim().Split('\n').Select(l => { var p = l.Trim().Split(',').Select(int.Parse).ToArray(); if (p.Length != 2 || p.Any(x => x < 0 || x >= n)) throw new FormatException("Invalid coordinate"); return (p[0], p[1]); }).ToArray();
        if (part == 1) return Distance(points, n, Math.Min(prefix, points.Length)).ToString();
        if (Distance(points, n, points.Length) >= 0) throw new Exception("No blocking byte"); int lo = 0, hi = points.Length;
        while (hi - lo > 1) { int mid = (hi + lo) / 2; if (Distance(points, n, mid) < 0) hi = mid; else lo = mid; }
        return $"{points[hi - 1].Item1},{points[hi - 1].Item2}";
    }
}
