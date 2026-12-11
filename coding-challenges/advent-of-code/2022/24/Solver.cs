namespace AoC2022;

public static class Day24
{
    public static int Solve(string input, int part)
    {
        var rows = input.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        int h = rows.Length - 2, w = rows[0].Length - 2;
        if (h <= 0 || w <= 0 || rows.Any(r => r.Length != w + 2)) throw new FormatException();
        var start = (x: rows[0].IndexOf('.') - 1, y: -1); var end = (x: rows[^1].IndexOf('.') - 1, y: h);
        var storms = new List<(int x, int y, int dx, int dy)>();
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
        { var d = rows[y + 1][x + 1] switch { '>' => (1, 0), '<' => (-1, 0), '^' => (0, -1), 'v' => (0, 1), '.' => (0, 0), _ => throw new FormatException() }; if (d != (0, 0)) storms.Add((x, y, d.Item1, d.Item2)); }
        int Gcd(int a, int b) => b == 0 ? a : Gcd(b, a % b);
        int period = w / Gcd(w, h) * h;
        var blocked = Enumerable.Range(0, period).Select(t => storms.Select(s => (((s.x + s.dx * t) % w + w) % w, ((s.y + s.dy * t) % h + h) % h)).ToHashSet()).ToArray();
        int Travel((int x, int y) from, (int x, int y) to, int time)
        {
            var q = new Queue<(int x, int y, int t)>(); q.Enqueue((from.x, from.y, time)); var seen = new HashSet<(int, int, int)> { (from.x, from.y, time % period) };
            while (q.TryDequeue(out var p))
            {
                if ((p.x, p.y) == to) return p.t;
                int t = p.t + 1;
                foreach (var (dx, dy) in new[] { (0, 0), (1, 0), (-1, 0), (0, 1), (0, -1) })
                {
                    int x = p.x + dx, y = p.y + dy;
                    if (((x, y) == start || (x, y) == end || x >= 0 && x < w && y >= 0 && y < h) && !blocked[t % period].Contains((x, y)) && seen.Add((x, y, t % period))) q.Enqueue((x, y, t));
                }
            }
            throw new ArgumentException("No route");
        }
        int first = Travel(start, end, 0);
        return part == 1 ? first : Travel(start, end, Travel(end, start, first));
    }
}
