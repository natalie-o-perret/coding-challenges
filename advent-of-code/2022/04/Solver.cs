namespace AoC2022;

public static class Day04
{
    public static int Solve(string input, int part) => input.Split('\n', StringSplitOptions.RemoveEmptyEntries).Count(l =>
    {
        var n = l.Split(['-', ',']).Select(int.Parse).ToArray();
        if (n.Length != 4 || n[0] > n[1] || n[2] > n[3]) throw new FormatException();
        return part == 1 ? n[0] <= n[2] && n[1] >= n[3] || n[2] <= n[0] && n[3] >= n[1] : n[0] <= n[3] && n[2] <= n[1];
    });
}
