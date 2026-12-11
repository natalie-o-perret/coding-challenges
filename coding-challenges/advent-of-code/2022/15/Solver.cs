using System.Text.RegularExpressions;
namespace AoC2022;

public static class Day15
{
    public static long Solve(string input, int part, long row = 2000000, long bound = 4000000)
    {
        var sensors = input.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(l =>
        {
            var n = Regex.Matches(l, @"-?\d+").Select(m => long.Parse(m.Value)).ToArray();
            if (n.Length != 4) throw new FormatException();
            return (x: n[0], y: n[1], bx: n[2], by: n[3], r: Math.Abs(n[0] - n[2]) + Math.Abs(n[1] - n[3]));
        }).ToArray();
        List<(long a, long b)> Coverage(long y, bool clip)
        {
            var ranges = sensors.Select(s => (s, width: s.r - Math.Abs(s.y - y))).Where(p => p.width >= 0).Select(p => (a: clip ? Math.Max(0, p.s.x - p.width) : p.s.x - p.width, b: clip ? Math.Min(bound, p.s.x + p.width) : p.s.x + p.width)).Where(p => p.a <= p.b).OrderBy(p => p.a);
            var merged = new List<(long a, long b)>();
            foreach (var p in ranges)
                if (merged.Count == 0 || p.a > merged[^1].b + 1) merged.Add(p);
                else merged[^1] = (merged[^1].a, Math.Max(merged[^1].b, p.b));
            return merged;
        }
        if (part == 1) return Coverage(row, false).Sum(p => p.b - p.a + 1) - sensors.Where(s => s.by == row).Select(s => s.bx).Distinct().LongCount();
        (long x, long y)? answer = null;
        void Gap(long a, long b, long y)
        {
            if (a > b) return;
            if (a != b || answer != null) throw new ArgumentException("Uncovered point is not unique");
            answer = (a, y);
        }
        for (long y = 0; y <= bound; y++)
        {
            long x = 0;
            foreach (var p in Coverage(y, true)) { Gap(x, p.a - 1, y); x = p.b + 1; }
            Gap(x, bound, y);
        }
        var result = answer ?? throw new ArgumentException("No uncovered point");
        return result.x * 4000000 + result.y;
    }
}
