using System.Text.RegularExpressions;
public static class Solver
{
    public static long Solve(string source, bool tree, long width = 101, long height = 103)
    {
        var robots = source.TrimEnd('\r', '\n').Split('\n').Select(line =>
        {
            var m = Regex.Match(line.TrimEnd('\r'), @"\Ap=(-?\d+),(-?\d+) v=(-?\d+),(-?\d+)\z");
            if (!m.Success) throw new ArgumentException("Invalid robot");
            return Enumerable.Range(1, 4).Select(i => long.Parse(m.Groups[i].Value)).ToArray();
        }).ToArray();
        long Mod(long a, long b) => (a % b + b) % b;
        (long x, long y)[] Positions(long t) => robots.Select(r => (Mod(Mod(r[0], width) + t * Mod(r[2], width), width), Mod(Mod(r[1], height) + t * Mod(r[3], height), height))).ToArray();
        if (tree)
        {
            // Maximise picture adjacency over the whole period, penalising overlaps.
            long a = width, b = height;
            while (b != 0) (a, b) = (b, a % b);
            long best = 0;
            (long, int) bestScore = (long.MinValue, 0);
            for (long t = 0; t < width / a * height; t++)
            {
                var p = Positions(t).ToHashSet();
                long adjacent = p.Sum(p0 => (p.Contains((p0.x + 1, p0.y)) ? 1L : 0L) + (p.Contains((p0.x, p0.y + 1)) ? 1L : 0L));
                var score = (adjacent - 4 * (robots.Length - p.Count), p.Count);
                if (score.CompareTo(bestScore) > 0) { best = t; bestScore = score; }
            }
            return best;
        }
        var q = new long[4];
        foreach (var (x, y) in Positions(100)) if (x != width / 2 && y != height / 2) q[(x > width / 2 ? 1 : 0) + (y > height / 2 ? 2 : 0)]++;
        return q.Aggregate(1L, (a, b) => a * b);
    }
}
