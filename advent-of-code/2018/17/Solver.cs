using System;
using System.Linq;
using System.Collections.Generic;
using System.Text.RegularExpressions;
public static class Puzzle
{
    public static (int, int) Solve(string source)
    {
        var clay = new HashSet<(int, int)>();
        foreach (string line in source.Trim().Split('\n'))
        {
            var m = Regex.Match(line.TrimEnd('\r'), @"^([xy])=(\d+), ([xy])=(\d+)\.\.(\d+)$"); if (!m.Success || m.Groups[1].Value == m.Groups[3].Value) throw new FormatException("Invalid vein");
            int fixedValue = int.Parse(m.Groups[2].Value), lo = int.Parse(m.Groups[4].Value), hi = int.Parse(m.Groups[5].Value); if (lo > hi) throw new FormatException("Reversed vein");
            for (int n = lo; n <= hi; n++) clay.Add(m.Groups[1].Value == "x" ? (fixedValue, n) : (n, fixedValue));
        }
        int ymin = clay.Min(p => p.Item2), ymax = clay.Max(p => p.Item2); var flowing = new HashSet<(int, int)>(); var settled = new HashSet<(int, int)>();
        bool Blocked(int x, int y) => clay.Contains((x, y)) || settled.Contains((x, y));
        bool Fill(int x, int y)
        {
            if (y > ymax) return false; if (Blocked(x, y)) return true; flowing.Add((x, y)); if (!Fill(x, y + 1)) return false;
            (int, bool) Scan(int direction) { int n = x; while (true) { if (clay.Contains((n + direction, y))) return (n, true); n += direction; flowing.Add((n, y)); if (!Fill(n, y + 1)) return (n, false); } }
            var (left, lc) = Scan(-1); var (right, rc) = Scan(1); if (lc && rc) for (int n = left; n <= right; n++) settled.Add((n, y)); return lc && rc;
        }
        Fill(500, 0); return (flowing.Count(p => p.Item2 >= ymin && p.Item2 <= ymax), settled.Count(p => p.Item2 >= ymin && p.Item2 <= ymax));
    }
    public static void Check() { if (Solve("x=498, y=1..2\nx=501, y=1..3\ny=3, x=500..501") != (4, 0) || Solve("x=495, y=2..7\ny=7, x=495..501\nx=501, y=3..7\nx=498, y=2..4\nx=506, y=1..2\nx=498, y=10..13\nx=504, y=10..13\ny=13, x=498..504") != (57, 29) || Solve("y=2, x=499..501") != (2, 0) || Solve("x=499, y=1..3\nx=501, y=1..3\ny=3, x=499..501") != (8, 2)) throw new Exception("Self-check failed"); }
}
