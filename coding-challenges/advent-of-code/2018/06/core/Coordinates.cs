public static class Coordinates
{
    public static long Solve(string source, int part, long threshold = 10000)
    {
        var ps = source
            .Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .Select(l =>
            {
                var s = l.Split(',');
                if (s.Length != 2)
                    throw new FormatException("Invalid coordinate");
                var x = long.Parse(s[0]);
                var y = long.Parse(s[1]);
                if (x < -1000000000 || x > 1000000000 || y < -1000000000 || y > 1000000000)
                    throw new FormatException("Coordinate out of bounds");
                return (x, y);
            })
            .ToArray();
        if (ps.Length == 0 || ps.Distinct().Count() != ps.Length)
            throw new FormatException("Expected distinct coordinates");
        var xs = ps.Select(p => p.x).Order().ToArray();
        var ys = ps.Select(p => p.y).Order().ToArray();
        var xmin = xs[0];
        var xmax = xs[^1];
        var ymin = ys[0];
        var ymax = ys[^1];
        if (part == 1)
        {
            var areas = new long[ps.Length];
            var infinite = new bool[ps.Length];
            for (var y = ymin; y <= ymax; y++)
            for (var x = xmin; x <= xmax; x++)
            {
                long best = long.MaxValue;
                var owner = -1;
                for (var i = 0; i < ps.Length; i++)
                {
                    var d = Math.Abs(x - ps[i].x) + Math.Abs(y - ps[i].y);
                    if (d < best)
                    {
                        best = d;
                        owner = i;
                    }
                    else if (d == best)
                        owner = -1;
                }
                if (owner >= 0)
                {
                    areas[owner]++;
                    if (x == xmin || x == xmax || y == ymin || y == ymax)
                        infinite[owner] = true;
                }
            }
            return areas.Where((a, i) => !infinite[i]).DefaultIfEmpty().Max();
        }
        var minimum = ps.Sum(p =>
            Math.Abs(p.x - xs[ps.Length / 2]) + Math.Abs(p.y - ys[ps.Length / 2])
        );
        if (threshold <= minimum)
            return 0;
        // Outside this margin, one axis alone reaches the threshold.
        var margin = (threshold - 1) / ps.Length;
        var yc = new List<long>();
        for (var y = ymin - margin; y <= ymax + margin; y++)
            yc.Add(ys.Sum(p => Math.Abs(y - p)));
        yc.Sort();
        long total = 0;
        for (var x = xmin - margin; x <= xmax + margin; x++)
        {
            var limit = threshold - xs.Sum(p => Math.Abs(x - p));
            int lo = 0,
                hi = yc.Count;
            while (lo < hi)
            {
                var mid = lo + (hi - lo) / 2;
                if (yc[mid] < limit)
                    lo = mid + 1;
                else
                    hi = mid;
            }
            total = checked(total + lo);
        }
        return total;
    }
}
