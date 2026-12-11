using System.Numerics;
using System.Text.RegularExpressions;

public static class Day
{
    public static BigInteger Solve(string text, int part)
    {
        BigInteger total = 0;
        foreach (var line in text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'))
        {
            var m = Regex.Match(line, @"^([0-9]+)-([0-9]+) ([a-z]): ([a-z]+)$");
            if (!m.Success) throw new FormatException("Invalid policy");
            int lo = int.Parse(m.Groups[1].Value), hi = int.Parse(m.Groups[2].Value);
            char c = m.Groups[3].Value[0];
            string p = m.Groups[4].Value;
            if (lo < 1 || lo > hi || (part == 2 && hi > p.Length)) throw new FormatException("Invalid policy bounds");
            int n = p.Count(x => x == c);
            if (part == 1 ? lo <= n && n <= hi : (p[lo - 1] == c) != (p[hi - 1] == c)) total++;
        }
        return total;
    }
}
