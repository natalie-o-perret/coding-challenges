using System;
using System.Collections.Generic;
using System.Linq;
public static class Puzzle
{
    public static Dictionary<(int X, int Y), int> Trace(string line)
    {
        var visited = new Dictionary<(int, int), int>();
        int x = 0, y = 0, steps = 0;
        foreach (var token in line.Split(','))
        {
            if (token.Length < 2 || !int.TryParse(token[1..], out int count) || count < 0) throw new ArgumentException("invalid wire segment");
            var (dx, dy) = token[0] switch { 'U' => (0, 1), 'D' => (0, -1), 'L' => (-1, 0), 'R' => (1, 0), _ => throw new ArgumentException("invalid direction") };
            for (int i = 0; i < count; i++) { x += dx; y += dy; steps++; if (x != 0 || y != 0) visited.TryAdd((x, y), steps); }
        }
        return visited;
    }
    public static long Solve(string text, int part)
    {
        var lines = text.Trim().Split('\n', StringSplitOptions.TrimEntries);
        if (lines.Length != 2) throw new ArgumentException("expected two wires");
        var a = Trace(lines[0]); var b = Trace(lines[1]);
        return a.Keys.Intersect(b.Keys).Min(p => part == 1 ? Math.Abs(p.X) + Math.Abs(p.Y) : a[p] + b[p]);
    }
    public static bool Check() => Solve("R8,U5,L5,D3\nU7,R6,D4,L4", 1) == 6 && Solve("R8,U5,L5,D3\nU7,R6,D4,L4", 2) == 30 && Trace("R2,L2,R2")[(1, 0)] == 1;
}
