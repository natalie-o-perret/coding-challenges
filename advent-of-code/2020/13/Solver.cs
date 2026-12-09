using System;
using System.Linq;
using System.Numerics;

public static class Solver
{
    static BigInteger Natural(string s)
    {
        if (s.Length == 0 || !s.All(char.IsAsciiDigit))
            throw new ArgumentException("Invalid integer");
        return BigInteger.Parse(s);
    }

    static BigInteger Mod(BigInteger n, BigInteger m) => (n % m + m) % m;

    static BigInteger Inverse(BigInteger a, BigInteger m)
    {
        BigInteger r = a,
            s = m,
            x = 1,
            y = 0;
        while (s != 0)
        {
            var q = r / s;
            (r, s) = (s, r - q * s);
            (x, y) = (y, x - q * y);
        }
        if (r != 1)
            throw new ArgumentException("No inverse");
        return Mod(x, m);
    }

    public static BigInteger Solve(string source, int part)
    {
        var lines = source.Trim().Replace("\r\n", "\n").Split('\n');
        if (lines.Length != 2)
            throw new ArgumentException("Invalid schedule");
        var time = Natural(lines[0]);
        var buses = lines[1]
            .Split(',')
            .Select((s, i) => (s, i))
            .Where(p => p.s != "x")
            .Select(p => (offset: (BigInteger)p.i, bus: Natural(p.s)))
            .ToArray();
        if (buses.Length == 0 || buses.Any(p => p.bus <= 0))
            throw new ArgumentException("Invalid buses");
        if (part == 1)
        {
            var (wait, bus) = buses
                .Select(p => (wait: Mod(-time, p.bus), p.bus))
                .OrderBy(p => p.wait)
                .ThenBy(p => p.bus)
                .First();
            return wait * bus;
        }
        BigInteger t = 0,
            period = 1;
        foreach (var (offset, bus) in buses)
        {
            var g = BigInteger.GreatestCommonDivisor(period, bus);
            var delta = -offset - t;
            if (delta % g != 0)
                throw new ArgumentException("Inconsistent schedule");
            var m = bus / g;
            var step = m == 1 ? 0 : Mod(delta / g * Inverse(period / g, m), m);
            t += period * step;
            period *= m;
            t = Mod(t, period);
        }
        return t;
    }

    public static void Check()
    {
        const string s = "939\n7,13,x,x,59,x,31,19";
        if (
            Solve(s, 1) != 295
            || Solve(s, 2) != 1068781
            || Solve("0\n6,x,8", 2) != 6
            || Solve("10\n5,7", 1) != 0
        )
            throw new Exception("Assertion failed");
    }
}
