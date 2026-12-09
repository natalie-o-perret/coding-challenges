using System;
using System.Linq;
using System.Numerics;

public static class Solver
{
    public static BigInteger Solve(string source, int part, int preamble = 25)
    {
        var a = source
            .Trim()
            .Split('\n')
            .Select(raw =>
            {
                var s = raw.TrimEnd('\r');
                if (s.Length == 0 || !s.All(char.IsAsciiDigit))
                    throw new ArgumentException("Invalid number");
                var n = BigInteger.Parse(s);
                if (n <= 0)
                    throw new ArgumentException("Expected positive number");
                return n;
            })
            .ToArray();
        if (preamble < 2 || a.Length <= preamble)
            throw new ArgumentException("Not enough numbers");
        BigInteger? invalid = null;
        for (int i = preamble; i < a.Length; i++)
        {
            bool valid = false;
            for (int j = i - preamble; j < i; j++)
            for (int k = j + 1; k < i; k++)
                if (a[j] + a[k] == a[i])
                    valid = true;
            if (!valid)
            {
                invalid = a[i];
                break;
            }
        }
        var target = invalid ?? throw new ArgumentException("No invalid number");
        if (part == 1)
            return target;
        for (int start = 0; start < a.Length; start++)
        {
            BigInteger total = 0;
            for (int end = start; end < a.Length; end++)
            {
                total += a[end];
                if (total == target && end > start)
                {
                    var span = a[start..(end + 1)];
                    return span.Min() + span.Max();
                }
                if (total >= target)
                    break;
            }
        }
        throw new ArgumentException("No contiguous range");
    }

    public static void Check()
    {
        const string s =
            "35\n20\n15\n25\n47\n40\n62\n55\n65\n95\n102\n117\n150\n182\n127\n219\n299\n277\n309\n576";
        if (Solve(s, 1, 5) != 127 || Solve(s, 2, 5) != 62 || Solve("1\n2\n3\n4\n5\n10", 1, 5) != 10)
            throw new Exception("Assertion failed");
    }
}
