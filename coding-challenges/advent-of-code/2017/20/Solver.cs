using System;
using System.Collections.Generic;
using System.Linq;
using System.Numerics;
using System.Text.RegularExpressions;
public static class Solver
{
    static BigInteger[][] Parse(string source)
    {
        string pattern = @"^p=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*v=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*a=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>$";
        var result = source.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(line =>
        {
            var m = Regex.Match(line.Trim(), pattern); if (!m.Success) throw new FormatException("Invalid particle");
            return Enumerable.Range(1, 9).Select(i => BigInteger.Parse(m.Groups[i].Value)).ToArray();
        }).ToArray(); if (result.Length == 0) throw new FormatException("No particles"); return result;
    }
    public static int Closest(string source)
    {
        var particles = Parse(source);
        (BigInteger, BigInteger, BigInteger) Key(BigInteger[] p)
        {
            BigInteger a = 0, b = 0, c = 0;
            for (int axis = 0; axis < 3; axis++)
            {
                var x = p[axis]; var v = p[axis + 3]; var acc = p[axis + 6]; int sign = (acc != 0 ? acc : v != 0 ? v : x).Sign;
                a += sign * acc; b += sign * (acc + 2 * v); c += sign * 2 * x;
            }
            return (a, b, c);
        }
        return Enumerable.Range(0, particles.Length).MinBy(i => Key(particles[i]));
    }
    static BigInteger Sqrt(BigInteger n)
    {
        BigInteger low = 0, high = n + 1;
        while (high - low > 1) { var mid = (low + high) / 2; if (mid * mid <= n) low = mid; else high = mid; }
        return low;
    }
    static HashSet<BigInteger>? Roots(BigInteger a, BigInteger b, BigInteger c)
    {
        if (a == 0) { if (b == 0) return c == 0 ? null : new(); return -c % b == 0 && -c / b >= 0 ? new() { -c / b } : new(); }
        var d = b * b - 4 * a * c; var result = new HashSet<BigInteger>(); if (d < 0) return result;
        var r = Sqrt(d); if (r * r != d) return result;
        foreach (var n in new[] { -b - r, -b + r }) if (n % (2 * a) == 0 && n / (2 * a) >= 0) result.Add(n / (2 * a)); return result;
    }
    public static int Survivors(string source)
    {
        var particles = Parse(source); var events = new SortedDictionary<BigInteger, List<(int, int)>>();
        for (int i = 0; i < particles.Length; i++) for (int j = 0; j < i; j++)
        {
            HashSet<BigInteger>? times = null;
            for (int axis = 0; axis < 3; axis++)
            {
                var p = particles[i][axis] - particles[j][axis]; var v = particles[i][axis + 3] - particles[j][axis + 3]; var a = particles[i][axis + 6] - particles[j][axis + 6];
                var t = Roots(a, a + 2 * v, 2 * p); if (t != null) { if (times == null) times = t; else times.IntersectWith(t); }
            }
            foreach (var t in times ?? new() { BigInteger.Zero }) { if (!events.ContainsKey(t)) events[t] = new(); events[t].Add((i, j)); }
        }
        var alive = Enumerable.Repeat(true, particles.Length).ToArray();
        foreach (var pairs in events.Values) { var removed = new HashSet<int>(); foreach (var (i, j) in pairs) if (alive[i] && alive[j]) { removed.Add(i); removed.Add(j); } foreach (int i in removed) alive[i] = false; }
        return alive.Count(x => x);
    }
}
