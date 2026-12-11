namespace AoC2022;

public static class Day08
{
    public static int Solve(string input, int part)
    {
        var rows = input.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        int h = rows.Length, w = rows[0].Length, visible = 0, best = 0;
        if (rows.Any(r => r.Length != w || r.Any(c => !char.IsAsciiDigit(c)))) throw new FormatException();
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
        {
            int score = 1; bool seen = false;
            foreach (var (dx, dy) in new[] { (1, 0), (-1, 0), (0, 1), (0, -1) })
            {
                int a = x + dx, b = y + dy, distance = 0;
                while (a >= 0 && a < w && b >= 0 && b < h)
                {
                    distance++;
                    if (rows[b][a] >= rows[y][x]) break;
                    a += dx; b += dy;
                }
                seen |= a < 0 || a >= w || b < 0 || b >= h;
                score *= distance;
            }
            if (seen) visible++;
            best = Math.Max(best, score);
        }
        return part == 1 ? visible : best;
    }
}
