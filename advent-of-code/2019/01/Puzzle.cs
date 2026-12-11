using System;
using System.Linq;
public static class Puzzle
{
    public static long Solve(string text, int part)
    {
        long total = 0;
        foreach (var token in text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))
        {
            long mass = long.Parse(token);
            if (mass < 0) throw new ArgumentException("negative mass");
            long fuel = mass / 3 - 2;
            total += part == 1 ? fuel : Math.Max(0, fuel);
            while (part == 2 && fuel > 0) { fuel = Math.Max(0, fuel / 3 - 2); total += fuel; }
        }
        return total;
    }
    public static bool Check() => Solve("12 14 1969 100756", 1) == 34241 && Solve("12 14 1969 100756", 2) == 51316 && Solve("0 2", 2) == 0 && Solve("2", 1) == -2;
}
