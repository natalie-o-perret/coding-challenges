using System.Text.RegularExpressions;

public static class Solver
{
    const string Sample = "7,1\n11,1\n11,7\n9,7\n9,5\n2,5\n2,3\n7,3";
    const string Notch = "0,0\n4,0\n4,4\n3,4\n3,1\n1,1\n1,4\n0,4";
    const string Thin = "0,0\n3,0\n3,3\n2,3\n2,1\n1,1\n1,3\n0,3";
    const string Neck = "0,0\n10,0\n10,10\n8,10\n8,6\n6,6\n6,4\n8,4\n8,2\n2,2\n2,4\n5,4\n5,10\n0,10";

    static long[] Axis(IEnumerable<long> values)
    {
        var sorted = values.Distinct().Order().ToArray();
        var result = new List<long> { sorted[0] - 1 };
        foreach (var value in sorted)
        {
            if (value > result[^1] + 1) result.Add(result[^1] + 1);
            result.Add(value);
        }
        result.Add(sorted[^1] + 1);
        return result.ToArray();
    }

    public static long Solve(string source, bool filled)
    {
        var points = source.Trim().Split('\n').Select(line =>
        {
            line = line.TrimEnd('\r');
            if (!Regex.IsMatch(line, "^[0-9]+,[0-9]+$")) throw new FormatException("expected x,y");
            var pair = line.Split(',').Select(long.Parse).ToArray();
            if (pair.Any(v => v > 1_000_000_000)) throw new FormatException("coordinate bound");
            return (X: pair[0], Y: pair[1]);
        }).ToArray();
        int n = points.Length;
        if (n < 2 || n > 2000 || points.Distinct().Count() != n) throw new FormatException("red tile count or duplicates");
        Func<(long X, long Y), (long X, long Y), bool> valid = (_, _) => true;
        if (filled)
        {
            if (n < 4) throw new FormatException("expected polygon");
            for (int i = 0; i < n; i++)
            {
                var a = points[i]; var b = points[(i + 1) % n];
                if (a.X != b.X && a.Y != b.Y) throw new FormatException("nonorthogonal edge");
                for (int j = 0; j < i; j++)
                {
                    var c = points[j]; var d = points[(j + 1) % n];
                    long l = Math.Max(Math.Min(a.X, b.X), Math.Min(c.X, d.X));
                    long r = Math.Min(Math.Max(a.X, b.X), Math.Max(c.X, d.X));
                    long t = Math.Max(Math.Min(a.Y, b.Y), Math.Min(c.Y, d.Y));
                    long bottom = Math.Min(Math.Max(a.Y, b.Y), Math.Max(c.Y, d.Y));
                    bool adjacent = i == j + 1 || (j == 0 && i == n - 1);
                    if (l <= r && t <= bottom && (!adjacent || l != r || t != bottom))
                        throw new FormatException("self intersection");
                }
            }
            var xs = Axis(points.Select(p => p.X)); var ys = Axis(points.Select(p => p.Y));
            int w = xs.Length, h = ys.Length;
            if ((long)w * h > 4_000_000) throw new FormatException("compressed grid bound");
            var xi = xs.Select((v, i) => (v, i)).ToDictionary(p => p.v, p => p.i);
            var yi = ys.Select((v, i) => (v, i)).ToDictionary(p => p.v, p => p.i);
            var grid = new byte[w * h];
            for (int i = 0; i < n; i++)
            {
                var a = points[i]; var b = points[(i + 1) % n];
                for (int y = Math.Min(yi[a.Y], yi[b.Y]); y <= Math.Max(yi[a.Y], yi[b.Y]); y++)
                    for (int x = Math.Min(xi[a.X], xi[b.X]); x <= Math.Max(xi[a.X], xi[b.X]); x++) grid[y * w + x] = 1;
            }
            // Continuous exterior necks can lie between adjacent integer columns.
            for (int row = 0; row < h; row++)
            {
                var crossings = new List<int>();
                for (int i = 0; i < n; i++)
                {
                    var a = points[i]; var b = points[(i + 1) % n];
                    if (a.X == b.X && Math.Min(a.Y, b.Y) <= ys[row] && ys[row] < Math.Max(a.Y, b.Y))
                        crossings.Add(xi[a.X]);
                }
                crossings.Sort();
                if (crossings.Count % 2 != 0) throw new FormatException("odd scanline crossings");
                for (int i = 0; i < crossings.Count; i += 2)
                    for (int col = crossings[i]; col <= crossings[i + 1]; col++) grid[row * w + col] = 1;
            }
            var prefix = new int[h + 1, w + 1];
            for (int y = 0; y < h; y++)
                for (int x = 0; x < w; x++)
                    prefix[y + 1, x + 1] = (grid[y * w + x] == 0 ? 1 : 0) + prefix[y, x + 1] + prefix[y + 1, x] - prefix[y, x];
            valid = (a, b) =>
            {
                int l = Math.Min(xi[a.X], xi[b.X]), r = Math.Max(xi[a.X], xi[b.X]);
                int t = Math.Min(yi[a.Y], yi[b.Y]), bottom = Math.Max(yi[a.Y], yi[b.Y]);
                return prefix[bottom + 1, r + 1] - prefix[t, r + 1] - prefix[bottom + 1, l] + prefix[t, l] == 0;
            };
        }
        long best = 0;
        for (int i = 0; i < n; i++)
            for (int j = 0; j < i; j++)
            {
                long area = checked((Math.Abs(points[i].X - points[j].X) + 1) * (Math.Abs(points[i].Y - points[j].Y) + 1));
                if (area > best && valid(points[i], points[j])) best = area;
            }
        return best;
    }

    public static void SelfTest()
    {
        if (Solve(Sample, false) != 50 || Solve(Sample, true) != 24 || Solve(Notch, false) != 25 || Solve(Notch, true) != 10 || Solve(Thin, true) != 16 ||
            Solve("0,0\n1000000000,0\n1000000000,1000000000\n0,1000000000", true) != 1000000002000000001 ||
            Solve(Neck, false) != 121 || Solve(Neck, true) != 42)
            throw new Exception("rectangle assertion failed");
    }
}
