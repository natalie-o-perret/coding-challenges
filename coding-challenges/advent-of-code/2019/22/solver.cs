using System;
using System.Linq;
using System.Numerics;

public static class Day
{
    static BigInteger Mod(BigInteger x, BigInteger n) => (x % n + n) % n;
    static BigInteger Inverse(BigInteger a, BigInteger n)
    {
        BigInteger r = n, s = Mod(a, n), t = 0, u = 1;
        while (s != 0) { var q = r / s; (r, s) = (s, r - q * s); (t, u) = (u, t - q * u); }
        if (r != 1) throw new ArgumentException("Shuffle is not invertible");
        return Mod(t, n);
    }
    static (BigInteger, BigInteger) Affine(string text, BigInteger n)
    {
        if (n <= 1) throw new ArgumentException("Invalid deck size");
        BigInteger a = 1, b = 0;
        foreach (var line in text.Replace("\r", "").Split('\n').Where(l => !string.IsNullOrWhiteSpace(l)))
        {
            BigInteger c, d;
            if (line == "deal into new stack") (c, d) = (-1, -1);
            else if (line.StartsWith("cut ")) (c, d) = (1, -BigInteger.Parse(line[4..]));
            else if (line.StartsWith("deal with increment "))
            {
                (c, d) = (BigInteger.Parse(line[20..]), 0);
                if (BigInteger.GreatestCommonDivisor(c, n) != 1) throw new ArgumentException("Increment must permute deck");
            }
            else throw new ArgumentException("Unknown shuffle");
            (a, b) = (Mod(c * a, n), Mod(c * b + d, n));
        }
        return (a, b);
    }
    public static BigInteger Shuffle(string text, BigInteger n, BigInteger count, BigInteger pos, bool backwards)
    {
        if (count < 0) throw new ArgumentException("Negative repetitions");
        var (a, b) = Affine(text, n);
        BigInteger c = 1, d = 0;
        for (var e = count; e > 0; e /= 2)
        {
            if (!e.IsEven) (c, d) = (Mod(a * c, n), Mod(a * d + b, n));
            (a, b) = (Mod(a * a, n), Mod(a * b + b, n));
        }
        return Mod(backwards ? (pos - d) * Inverse(c, n) : c * pos + d, n);
    }
    public static BigInteger Answer(string text, bool part2) => part2
        ? Shuffle(text, BigInteger.Parse("119315717514047"), BigInteger.Parse("101741582076661"), 2020, true)
        : Shuffle(text, 10007, 1, 2019, false);
    public static void Checks()
    {
        const string sample = "deal with increment 7\ndeal into new stack\ndeal into new stack";
        if (!Enumerable.Range(0, 10).Select(i => Shuffle(sample, 10, 1, i, true)).SequenceEqual(new BigInteger[] { 0, 3, 6, 9, 2, 5, 8, 1, 4, 7 }) || Shuffle("cut -3", 10, 7, 4, false) != 5 || Shuffle("cut -3", 10, 7, 5, true) != 4)
            throw new Exception("Shuffle self-check failed");
        var n = BigInteger.Pow(10, 80) + 7;
        var cut = BigInteger.Parse("123456789012345678901234567890");
        if (Shuffle($"cut {cut}", n, 11, 42, true) != Mod(42 + 11 * cut, n)) throw new Exception("Big shuffle self-check failed");
    }
}
