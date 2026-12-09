using System.Numerics;
using System.Text.RegularExpressions;

public static class Solver
{
    public static BigInteger[][] Parse(string text)
    {
        var points = text.Trim().Split('\n').Select(line =>
        {
            var m = Regex.Match(line.Trim(), @"^position=<\s*(-?\d+),\s*(-?\d+)>\s+velocity=<\s*(-?\d+),\s*(-?\d+)>$");
            if (!m.Success) throw new FormatException("Invalid point");
            return Enumerable.Range(1, 4).Select(i => BigInteger.Parse(m.Groups[i].Value)).ToArray();
        }).ToArray();
        if (points.Length == 0) throw new FormatException("No points");
        return points;
    }
    static BigInteger Div(BigInteger a, BigInteger b)
    {
        var q = BigInteger.DivRem(a, b, out var r);
        return r != 0 && r.Sign != b.Sign ? q - 1 : q;
    }
    static (BigInteger, BigInteger, BigInteger, BigInteger) Bounds(BigInteger[][] p, BigInteger t)
    {
        var xs = p.Select(v => v[0] + v[2] * t).ToArray();
        var ys = p.Select(v => v[1] + v[3] * t).ToArray();
        return (xs.Min(), xs.Max(), ys.Min(), ys.Max());
    }
    static BigInteger Area(BigInteger[][] p, BigInteger t)
    {
        var (x0, x1, y0, y1) = Bounds(p, t);
        return (x1 - x0 + 1) * (y1 - y0 + 1);
    }
    public static BigInteger Alignment(BigInteger[][] points)
    {
        var cuts = new SortedSet<BigInteger> { 0 };
        foreach (var p in points) foreach (var q in points) for (int axis = 0; axis < 2; axis++)
        {
            var dv = p[axis + 2] - q[axis + 2];
            if (dv == 0) continue;
            var t = Div(q[axis] - p[axis], dv);
            if (t >= 0) { cuts.Add(t); cuts.Add(t + 1); }
        }
        var candidates = new HashSet<BigInteger>(cuts);
        var sorted = cuts.ToArray();
        for (int i = 1; i < sorted.Length; i++)
        {
            var lo = sorted[i - 1]; var hi = sorted[i];
            if (hi - lo <= 2) continue;
            var a0 = Area(points, lo); var a1 = Area(points, lo + 1); var a2 = Area(points, lo + 2);
            var a = (a2 - 2 * a1 + a0) / 2; var b = a1 - a0 - a;
            if (a <= 0) continue;
            var v = Div(-b, 2 * a);
            foreach (var d in new[] { v, v + 1 }) candidates.Add(BigInteger.Max(lo, BigInteger.Min(hi, lo + d)));
        }
        return candidates.OrderBy(t => Area(points, t)).ThenBy(t => t).First();
    }
    public static string Render(BigInteger[][] points, BigInteger time)
    {
        var (x0, x1, y0, y1) = Bounds(points, time);
        var occupied = points.Select(p => (p[0] + p[2] * time, p[1] + p[3] * time)).ToHashSet();
        var rows = new List<string>();
        for (var y = y0; y <= y1; y++)
        {
            var row = new System.Text.StringBuilder();
            for (var x = x0; x <= x1; x++) row.Append(occupied.Contains((x, y)) ? '#' : '.');
            rows.Add(row.ToString());
        }
        return string.Join("\n", rows);
    }
    public static void Checks()
    {
        if (Alignment(Parse("position=<0,0> velocity=<0,0>\nposition=<4,40> velocity=<-1,-2>")) != 20) throw new Exception("Global minimum assertion");
        var p = Parse("position=<0,0> velocity=<1,0>\nposition=<2000000000,0> velocity=<-1,0>");
        if (Alignment(p) != 1000000000 || Render(p, 1000000000) != "#") throw new Exception("Alignment assertion");
        if (Alignment(Parse("position=<0,0> velocity=<0,0>\nposition=<2,2> velocity=<0,0>")) != 0) throw new Exception("Stationary assertion");
    }
}
