using System;
using System.Collections.Generic;
using System.Linq;
public static class Puzzle
{
    public static (int X, int Y)[] ParseMap(string text)
    {
        var rows = text.Trim().Split('\n', StringSplitOptions.TrimEntries);
        if (rows.Length == 0 || rows[0].Length == 0 || rows.Any(r => r.Length != rows[0].Length || r.Any(c => c != '.' && c != '#'))) throw new ArgumentException("invalid map");
        return rows.SelectMany((r, y) => r.Select((c, x) => (c, x, y)).Where(p => p.c == '#').Select(p => (p.x, p.y))).ToArray();
    }
    static (int X, int Y) Direction((int X, int Y) a, (int X, int Y) b)
    {
        int dx = b.X - a.X, dy = b.Y - a.Y, x = Math.Abs(dx), y = Math.Abs(dy);
        while (y != 0) (x, y) = (y, x % y);
        return (dx / x, dy / x);
    }
    static int Visible((int X, int Y)[] points, (int X, int Y) a) => points.Where(b => b != a).Select(b => Direction(a, b)).Distinct().Count();
    public static long Vaporize((int X, int Y)[] points, (int X, int Y) station, int target)
    {
        var rays = points.Where(p => p != station).GroupBy(p => Direction(station, p)).ToDictionary(g => g.Key, g => new Queue<(int X, int Y)>(g.OrderBy(p => (long)(p.X - station.X) * (p.X - station.X) + (long)(p.Y - station.Y) * (p.Y - station.Y))));
        int Half((int X, int Y) d) => d.X > 0 || d.X == 0 && d.Y < 0 ? 0 : 1;
        var dirs = rays.Keys.ToArray();
        Array.Sort(dirs, (a, b) => Half(a) != Half(b) ? Half(a).CompareTo(Half(b)) : -((long)a.X * b.Y - (long)a.Y * b.X).CompareTo(0));
        int count = 0;
        while (rays.Values.Any(q => q.Count > 0))
            foreach (var d in dirs)
                if (rays[d].TryDequeue(out var p) && ++count == target) return 100L * p.X + p.Y;
        throw new ArgumentException("not enough asteroids");
    }
    public static long Solve(string text, int part)
    {
        var points = ParseMap(text); var station = points.MaxBy(p => Visible(points, p));
        return part == 1 ? Visible(points, station) : Vaporize(points, station, 200);
    }
    public static bool Check() => Solve(".#..#\n.....\n#####\n....#\n...##", 1) == 8 && Vaporize([(1, 1), (1, 0), (2, 1), (1, 2), (0, 1), (1, 3)], (1, 1), 5) == 103 && Vaporize([(0, 0), (2000000000, -1999999999), (1999999999, -1999999998)], (0, 0), 1) == 198000000001L;
}
