using System;
using System.Linq;
using System.Numerics;

public static class Solver
{
    public static long Solve(string source, int part)
    {
        var layers = source.Trim().Split('\n').Select(line =>
        {
            var f = line.Trim().Split(": ");
            if (f.Length != 2) throw new FormatException();
            long d = long.Parse(f[0]), r = long.Parse(f[1]);
            if (d < 0 || r < 1) throw new FormatException();
            return (d, p: checked(2 * (r - 1)), r);
        }).ToArray();
        if (part == 1) return layers.Where(l => l.p == 0 || l.d % l.p == 0).Sum(l => checked(l.d * l.r));
        if (layers.Any(l => l.p == 0)) return -1;
        BigInteger period = 1;
        foreach (var l in layers) period = period / BigInteger.GreatestCommonDivisor(period, l.p) * l.p;
        for (long delay = 0; delay < period; delay = checked(delay + 1))
            if (layers.All(l => checked(delay + l.d) % l.p != 0)) return delay;
        return -1;
    }
}
