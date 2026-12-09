using System;

public static class Solver
{
    public static long Judge(long a, long b, int pairs, long multipleA, long multipleB)
    {
        long matches = 0;
        for (int i = 0; i < pairs; i++)
        {
            do { a = a * 16807 % 2147483647; } while (a % multipleA != 0);
            do { b = b * 48271 % 2147483647; } while (b % multipleB != 0);
            if ((a & 65535) == (b & 65535)) matches++;
        }
        return matches;
    }
    public static long Solve(string source, int part)
    {
        var lines = source.Trim().Split('\n');
        if (lines.Length != 2) throw new FormatException();
        var seeds = new long[2];
        for (int i = 0; i < 2; i++)
        {
            string prefix = $"Generator {(char)('A' + i)} starts with ";
            if (!lines[i].StartsWith(prefix)) throw new FormatException();
            seeds[i] = long.Parse(lines[i][prefix.Length..].Trim());
            if (seeds[i] <= 0 || seeds[i] >= 2147483647) throw new FormatException();
        }
        return part == 1 ? Judge(seeds[0], seeds[1], 40000000, 1, 1) : Judge(seeds[0], seeds[1], 5000000, 4, 8);
    }
}
