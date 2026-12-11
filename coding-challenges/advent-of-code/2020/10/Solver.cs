using System;
using System.Collections.Generic;
using System.Linq;
using System.Numerics;

public static class Solver
{
    public static BigInteger Solve(string source, int part)
    {
        var a = source
            .Trim()
            .Split('\n')
            .Select(raw =>
            {
                var s = raw.TrimEnd('\r');
                if (s.Length == 0 || !s.All(char.IsAsciiDigit))
                    throw new ArgumentException("Invalid adapter");
                return BigInteger.Parse(s);
            })
            .Order()
            .ToArray();
        if (a[0] <= 0 || a.Distinct().Count() != a.Length)
            throw new ArgumentException("Duplicate or non-positive adapter");
        var chain = new[] { BigInteger.Zero }.Concat(a).Append(a[^1] + 3).ToArray();
        var gaps = chain.Zip(chain.Skip(1), (x, y) => y - x).ToArray();
        if (gaps.Any(g => g > 3))
            throw new ArgumentException("Disconnected adapters");
        if (part == 1)
            return (BigInteger)gaps.Count(g => g == 1) * gaps.Count(g => g == 3);
        var ways = new Dictionary<BigInteger, BigInteger> { { 0, 1 } };
        foreach (var n in chain.Skip(1))
            ways[n] =
                ways.GetValueOrDefault(n - 1)
                + ways.GetValueOrDefault(n - 2)
                + ways.GetValueOrDefault(n - 3);
        return ways[chain[^1]];
    }

    public static void Check()
    {
        const string s = "16\n10\n15\n5\n1\n11\n7\n19\n6\n12\n4";
        if (Solve(s, 1) != 35 || Solve(s, 2) != 8 || Solve("3", 2) != 1)
            throw new Exception("Assertion failed");
    }
}
