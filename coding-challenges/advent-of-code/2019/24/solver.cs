using System;
using System.Collections.Generic;
using System.Linq;
using System.Numerics;

public static class Day
{
    public static int Parse(string text)
    {
        var rows = text.Trim().Replace("\r", "").Split('\n');
        if (rows.Length != 5 || rows.Any(r => r.Length != 5 || r.Any(c => c != '.' && c != '#')))
            throw new ArgumentException("Expected a 5 by 5 bug grid");
        return rows.SelectMany((r, y) => r.Select((c, x) => c == '#' ? 1 << (5 * y + x) : 0)).Sum();
    }
    static IEnumerable<(int, int)> Neighbours(int i, bool recursive)
    {
        int x = i % 5, y = i / 5;
        foreach (var (dx, dy) in new[] { (1, 0), (-1, 0), (0, 1), (0, -1) })
        {
            int nx = x + dx, ny = y + dy;
            if (recursive && nx == 2 && ny == 2)
                for (int k = 0; k < 5; k++) yield return (1, dx == 1 ? k * 5 : dx == -1 ? k * 5 + 4 : dy == 1 ? k : 20 + k);
            else if (recursive && (nx < 0 || nx > 4 || ny < 0 || ny > 4))
                yield return (-1, nx < 0 ? 11 : nx > 4 ? 13 : ny < 0 ? 7 : 17);
            else if (nx >= 0 && nx < 5 && ny >= 0 && ny < 5) yield return (0, ny * 5 + nx);
        }
    }
    static Dictionary<int, int> Step(Dictionary<int, int> levels, bool recursive)
    {
        var result = new Dictionary<int, int>();
        int lo = levels.Count == 0 ? 0 : levels.Keys.Min(), hi = levels.Count == 0 ? 0 : levels.Keys.Max();
        for (int l = lo - (recursive ? 1 : 0); l <= hi + (recursive ? 1 : 0); l++)
        {
            int mask = 0;
            for (int i = 0; i < 25; i++)
            {
                if (recursive && i == 12) continue;
                int n = Neighbours(i, recursive).Sum(p => (levels.GetValueOrDefault(l + p.Item1) >> p.Item2) & 1);
                if (n == 1 || n == 2 && (levels.GetValueOrDefault(l) & (1 << i)) == 0) mask |= 1 << i;
            }
            if (mask != 0) result[l] = mask;
        }
        return result;
    }
    public static int Solve(string text, bool recursive, int minutes = 200)
    {
        int mask = Parse(text);
        if (recursive)
        {
            var levels = new Dictionary<int, int> { { 0, mask & ~(1 << 12) } };
            for (int t = 0; t < minutes; t++) levels = Step(levels, true);
            return levels.Values.Sum(m => (int)BitOperations.PopCount((uint)m));
        }
        var seen = new HashSet<int>();
        while (seen.Add(mask)) mask = Step(new() { { 0, mask } }, false).GetValueOrDefault(0);
        return mask;
    }
    public static void Checks()
    {
        const string sample = "....#\n#..#.\n#..##\n..#..\n#....";
        if (Solve(sample, false) != 2129920 || Solve(sample, true, 10) != 99 || Solve(".....\n.....\n..#..\n.....\n.....", true, 0) != 0)
            throw new Exception("Bug self-check failed");
    }
    public static int Answer(string text, bool part2) => Solve(text, part2);
}
