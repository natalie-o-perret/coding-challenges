public static class Solver
{
    const string Commands = "A^v<>";
    static (char c, int x, int y)[] Pad(string[] rows) => rows.SelectMany((row, y) => row.Select((c, x) => (c, x, y)).Where(k => k.c != ' ')).ToArray();
    static long[,] Costs((char c, int x, int y)[] pad, long[,] lower)
    {
        const long inf = long.MaxValue / 4; var result = new long[128, 128];
        for (int source = 0; source < pad.Length; source++)
        {
            var d = Enumerable.Repeat(inf, pad.Length * 5).ToArray(); var used = new bool[d.Length]; d[source * 5] = 0;
            for (int step = 0; step < d.Length; step++)
            {
                int state = Enumerable.Range(0, d.Length).Where(i => !used[i]).MinBy(i => d[i]); used[state] = true; int p = state / 5, last = state % 5;
                foreach (var (c, dx, dy) in new[] { ('^', 0, -1), ('v', 0, 1), ('<', -1, 0), ('>', 1, 0) }) { int q = Array.FindIndex(pad, k => k.x == pad[p].x + dx && k.y == pad[p].y + dy); if (q >= 0) { int v = q * 5 + Commands.IndexOf(c); d[v] = Math.Min(d[v], d[state] + lower[Commands[last], c]); } }
            }
            for (int target = 0; target < pad.Length; target++) result[pad[source].c, pad[target].c] = Enumerable.Range(0, 5).Min(k => d[target * 5 + k] + lower[Commands[k], 'A']);
        }
        return result;
    }
    public static long Solve(string text, int depth)
    {
        var lower = new long[128, 128]; for (int i = 0; i < 128; i++) for (int j = 0; j < 128; j++) lower[i, j] = 1;
        for (int i = 0; i < depth; i++) lower = Costs(Pad([" ^A", "<v>"]), lower); var numeric = Costs(Pad(["789", "456", "123", " 0A"]), lower); long total = 0;
        foreach (var raw in text.Trim().Split('\n')) { var code = raw.Trim(); if (code.Length < 2 || code[^1] != 'A' || code[..^1].Any(c => c < '0' || c > '9')) throw new FormatException("Invalid code"); char prev = 'A'; long n = 0; foreach (char c in code) { n = checked(n + numeric[prev, c]); prev = c; } total = checked(total + checked(long.Parse(code[..^1]) * n)); }
        return total;
    }
}
