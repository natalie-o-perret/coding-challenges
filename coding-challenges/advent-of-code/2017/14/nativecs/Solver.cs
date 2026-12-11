using System;
using System.Collections.Generic;
using System.Linq;

public static class Solver
{
    public static long RegionCount(IEnumerable<int> cells)
    {
        var remaining = new HashSet<int>(cells);
        long groups = 0;
        while (remaining.Count > 0)
        {
            var pending = new Stack<int>();
            int first = remaining.First();
            remaining.Remove(first);
            pending.Push(first);
            groups++;
            while (pending.TryPop(out int n))
            {
                void Visit(int other) { if (remaining.Remove(other)) pending.Push(other); }
                Visit(n - 128);
                Visit(n + 128);
                if (n % 128 > 0) Visit(n - 1);
                if (n % 128 < 127) Visit(n + 1);
            }
        }
        return groups;
    }
    public static long Solve(string source, int part)
    {
        string key = source.TrimEnd('\r', '\n');
        if (key.Length == 0 || key.Contains('\n') || key.Contains('\r')) throw new FormatException();
        var cells = new List<int>();
        for (int y = 0; y < 128; y++)
        {
            var bytes = Knot.Hash($"{key}-{y}");
            for (int i = 0; i < 16; i++)
                for (int bit = 0; bit < 8; bit++)
                    if ((bytes[i] & (128 >> bit)) != 0) cells.Add(y * 128 + i * 8 + bit);
        }
        return part == 1 ? cells.Count : RegionCount(cells);
    }
}
