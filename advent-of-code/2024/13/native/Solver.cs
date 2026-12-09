using System.Numerics;
using System.Text.RegularExpressions;
public static class Solver
{
    static (BigInteger, BigInteger, BigInteger) Gcd(BigInteger a, BigInteger b)
    {
        if (b == 0) return (a, 1, 0);
        var (g, x, y) = Gcd(b, a % b); return (g, y, x - a / b * y);
    }
    static BigInteger Floor(BigInteger a, BigInteger b) => a / b - (a % b < 0 ? 1 : 0);
    public static BigInteger Cost(BigInteger[] v, BigInteger? limit)
    {
        var (ax, ay, bx, by, px, py) = (v[0], v[1], v[2], v[3], v[4], v[5]);
        bool Valid(BigInteger a, BigInteger b) => a >= 0 && b >= 0 && (limit is null || (a <= limit && b <= limit));
        var det = ax * by - ay * bx;
        if (det != 0)
        {
            var na = px * by - py * bx; var nb = ax * py - ay * px;
            return na % det == 0 && nb % det == 0 && Valid(na / det, nb / det) ? 3 * (na / det) + nb / det : 0;
        }
        if (ax * py != ay * px || bx * py != by * px) return 0;
        var (u, w, t) = ax != 0 || bx != 0 ? (ax, bx, px) : (ay, by, py);
        if (u == 0 && w == 0) return 0;
        if (u == 0) return t % w == 0 && Valid(0, t / w) ? t / w : 0;
        if (w == 0) return t % u == 0 && Valid(t / u, 0) ? 3 * (t / u) : 0;
        var (g, x, y) = Gcd(u, w);
        if (t % g != 0) return 0;
        var (a, b, da, db) = (x * (t / g), y * (t / g), w / g, u / g);
        var lo = -Floor(a, da); var hi = Floor(b, db);
        if (limit is BigInteger m) { lo = BigInteger.Max(lo, -Floor(m - b, db)); hi = BigInteger.Min(hi, Floor(m - a, da)); }
        if (lo > hi) return 0;
        var k = 3 * da >= db ? lo : hi; return 3 * (a + k * da) + b - k * db;
    }
    public static BigInteger Solve(string source, bool shifted)
    {
        BigInteger total = 0;
        foreach (string block in source.Replace("\r\n", "\n").Trim().Split("\n\n"))
        {
            var m = Regex.Match(block, @"\AButton A: X\+(\d+), Y\+(\d+)\s+Button B: X\+(\d+), Y\+(\d+)\s+Prize: X=(\d+), Y=(\d+)\z");
            if (!m.Success) throw new ArgumentException("Invalid claw machine");
            var v = Enumerable.Range(1, 6).Select(i => BigInteger.Parse(m.Groups[i].Value)).ToArray();
            if (shifted) { v[4] += 10000000000000; v[5] += 10000000000000; }
            total += Cost(v, shifted ? null : 100);
        }
        return total;
    }
}
