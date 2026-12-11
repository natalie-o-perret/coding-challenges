public static class Solver
{
    public static long Solve(string text, int part)
    {
        var blocks = text.Trim().Replace("\r", "").Split("\n\n");
        var towels = blocks[0].Split(", ");
        if (towels.Any(t => t.Length == 0)) throw new FormatException("Empty towel");
        long total = 0;
        foreach (var d in blocks[1].Split('\n'))
        {
            var dp = new long[d.Length + 1]; dp[0] = 1;
            for (int i = 1; i <= d.Length; i++) foreach (var t in towels)
                if (i >= t.Length && d.AsSpan(i - t.Length, t.Length).SequenceEqual(t)) dp[i] = checked(dp[i] + dp[i - t.Length]);
            total = checked(total + (part == 1 ? (dp[^1] > 0 ? 1 : 0) : dp[^1]));
        }
        return total;
    }
}
