using System;
using System.Collections.Generic;
using System.Linq;

public static class Solver
{
    public static int Solve(string source, int turn)
    {
        if (turn < 1 || turn >= int.MaxValue)
            throw new ArgumentException("Invalid turn");
        var start = source
            .Trim()
            .Split(',')
            .Select(s =>
            {
                if (s.Length == 0 || !s.All(char.IsAsciiDigit))
                    throw new ArgumentException("Invalid number");
                int parsed = int.Parse(s);
                if (parsed == int.MaxValue)
                    throw new ArgumentException("Number too large");
                return parsed;
            })
            .ToArray();
        if (turn <= start.Length)
            return start[turn - 1];
        var last = new int[turn];
        var overflow = new Dictionary<int, int>();
        for (int i = 0; i < start.Length - 1; i++)
        {
            if (start[i] < turn)
                last[start[i]] = i + 1;
            else
                overflow[start[i]] = i + 1;
        }
        int n = start[^1];
        for (int i = start.Length; i < turn; i++)
        {
            int previous = n < turn ? last[n] : overflow.GetValueOrDefault(n);
            if (n < turn)
                last[n] = i;
            else
                overflow[n] = i;
            n = previous == 0 ? 0 : i - previous;
        }
        return n;
    }

    public static void Check()
    {
        if (
            Solve("0,3,6", 2020) != 436
            || Solve("1,3,2", 2020) != 1
            || Solve("1,2,1", 4) != 2
            || Solve("99999,0", 3) != 0
        )
            throw new Exception("Assertion failed");
    }
}
