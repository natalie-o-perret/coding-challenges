namespace AoC2022;

public static class Day12
{
    public static int Solve(string input, int part)
    {
        var rows = input.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        int h = rows.Length, w = rows[0].Length;
        if (rows.Any(r => r.Length != w)) throw new FormatException();
        var end = (x: -1, y: -1); var start = end;
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { if (rows[y][x] == 'E') end = (x, y); if (rows[y][x] == 'S') start = (x, y); }
        int Height(int x, int y) => rows[y][x] switch { 'S' => 0, 'E' => 25, var c when c is >= 'a' and <= 'z' => c - 'a', _ => throw new FormatException() };
        if (start.x < 0 || end.x < 0) throw new FormatException();
        var q = new Queue<(int x, int y, int d)>(); q.Enqueue((end.x, end.y, 0));
        var seen = new HashSet<(int, int)> { end };
        while (q.TryDequeue(out var p))
        {
            if (part == 1 ? (p.x, p.y) == start : Height(p.x, p.y) == 0) return p.d;
            foreach (var (dx, dy) in new[] { (1, 0), (-1, 0), (0, 1), (0, -1) })
            {
                int x = p.x + dx, y = p.y + dy;
                if (x >= 0 && x < w && y >= 0 && y < h && Height(x, y) >= Height(p.x, p.y) - 1 && seen.Add((x, y))) q.Enqueue((x, y, p.d + 1));
            }
        }
        throw new ArgumentException("No route");
    }
}
