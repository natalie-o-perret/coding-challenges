using System;

public static class Solver
{
    public static long Solve(string source, int part)
    {
        int x = 0, y = 0, peak = 0;
        foreach (var step in source.Trim().Split(','))
        {
            var (dx, dy) = step switch
            {
                "n" => (0, 1),
                "ne" => (1, 0),
                "se" => (1, -1),
                "s" => (0, -1),
                "sw" => (-1, 0),
                "nw" => (-1, 1),
                _ => throw new FormatException()
            };
            x += dx;
            y += dy;
            peak = Math.Max(peak, Math.Max(Math.Abs(x), Math.Max(Math.Abs(y), Math.Abs(x + y))));
        }
        return part == 1 ? Math.Max(Math.Abs(x), Math.Max(Math.Abs(y), Math.Abs(x + y))) : peak;
    }
}
