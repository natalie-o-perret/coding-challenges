using System;
using System.Collections.Generic;
using System.Linq;

public static class Solver
{
    public static int Solve(string source, int part)
    {
        var rows = source.Trim().Replace("\r\n", "\n").Split('\n');
        int h = rows.Length,
            w = rows[0].Length;
        if (w == 0 || rows.Any(r => r.Length != w || r.Any(c => !".L#".Contains(c))))
            throw new ArgumentException("Invalid seating grid");
        var seats = new HashSet<(int y, int x)>();
        var occupied = new HashSet<(int y, int x)>();
        for (int y = 0; y < h; y++)
        for (int x = 0; x < w; x++)
        {
            if (rows[y][x] != '.')
                seats.Add((y, x));
            if (rows[y][x] == '#')
                occupied.Add((y, x));
        }
        var neighbours = new Dictionary<(int, int), List<(int, int)>>();
        foreach (var (y, x) in seats)
        {
            var ns = new List<(int, int)>();
            for (int dy = -1; dy <= 1; dy++)
            for (int dx = -1; dx <= 1; dx++)
            {
                if (dy == 0 && dx == 0)
                    continue;
                for (
                    int ny = y + dy, nx = x + dx;
                    ny >= 0 && ny < h && nx >= 0 && nx < w;
                    ny += dy, nx += dx
                )
                {
                    if (seats.Contains((ny, nx)))
                    {
                        ns.Add((ny, nx));
                        break;
                    }
                    if (part == 1)
                        break;
                }
            }
            neighbours[(y, x)] = ns;
        }
        while (true)
        {
            var next = seats
                .Where(s =>
                {
                    int n = neighbours[s].Count(occupied.Contains);
                    return occupied.Contains(s) ? n < (part == 1 ? 4 : 5) : n == 0;
                })
                .ToHashSet();
            if (next.SetEquals(occupied))
                return next.Count;
            occupied = next;
        }
    }

    public static void Check()
    {
        const string s =
            "L.LL.LL.LL\nLLLLLLL.LL\nL.L.L..L..\nLLLL.LL.LL\nL.LL.LL.LL\nL.LLLLL.LL\n..L.L.....\nLLLLLLLLLL\nL.LLLLLL.L\nL.LLLLL.LL";
        if (Solve(s, 1) != 37 || Solve(s, 2) != 26 || Solve("...", 2) != 0)
            throw new Exception("Assertion failed");
    }
}
