namespace AoC2022;

public static class Day01
{
    public static long Solve(string input, int part) => input.Replace("\r", "").Trim().Split("\n\n").Select(g => g.Split('\n').Sum(long.Parse)).OrderDescending().Take(part == 1 ? 1 : 3).Sum();
}
