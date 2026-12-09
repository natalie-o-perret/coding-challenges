using System;
using System.Collections.Generic;
using System.Linq;

public static class Solver
{
    public static int Solve(string source, int dimensions, int cycles = 6)
    {
        if ((dimensions != 3 && dimensions != 4) || cycles < 0)
            throw new ArgumentException("Invalid dimensions/cycles");
        var rows = source.Trim().Replace("\r\n", "\n").Split('\n');
        if (
            rows[0].Length == 0
            || rows.Any(r => r.Length != rows[0].Length || r.Any(c => c != '.' && c != '#'))
        )
            throw new ArgumentException("Invalid Conway grid");
        var active = new HashSet<(int x, int y, int z, int w)>();
        for (int y = 0; y < rows.Length; y++)
        for (int x = 0; x < rows[0].Length; x++)
            if (rows[y][x] == '#')
                active.Add((x, y, 0, 0));
        var offsets = new List<(int, int, int, int)>();
        for (int a = -1; a <= 1; a++)
        for (int b = -1; b <= 1; b++)
        for (int c = -1; c <= 1; c++)
        for (int d = dimensions == 3 ? 0 : -1; d <= (dimensions == 3 ? 0 : 1); d++)
            if ((a, b, c, d) != (0, 0, 0, 0))
                offsets.Add((a, b, c, d));
        for (int cycle = 0; cycle < cycles; cycle++)
        {
            var counts = new Dictionary<(int, int, int, int), int>();
            foreach (var (x, y, z, w) in active)
            foreach (var (a, b, c, d) in offsets)
            {
                var p = (checked(x + a), checked(y + b), checked(z + c), checked(w + d));
                counts[p] = counts.GetValueOrDefault(p) + 1;
            }
            active = counts
                .Where(p => p.Value == 3 || p.Value == 2 && active.Contains(p.Key))
                .Select(p => p.Key)
                .ToHashSet();
        }
        return active.Count;
    }

    public static void Check()
    {
        if (
            Solve(".#.\n..#\n###", 3) != 112
            || Solve(".#.\n..#\n###", 4) != 848
            || Solve("#", 4) != 0
        )
            throw new Exception("Assertion failed");
    }
}
