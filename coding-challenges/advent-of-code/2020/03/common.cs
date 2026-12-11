using System.Numerics;

public static class Day
{
    public static BigInteger Solve(string text, int part)
    {
        var rows = text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n');
        int width = rows[0].Length;
        if (width == 0 || rows.Any(r => r.Length != width || r.Any(c => c != '.' && c != '#'))) throw new FormatException("Invalid tree map");
        BigInteger Trees(int dx, int dy)
        {
            BigInteger count = 0;
            for (int y = dy; y < rows.Length; y += dy)
                if (rows[y][(int)((long)y / dy * dx % width)] == '#') count++;
            return count;
        }
        return part == 1 ? Trees(3, 1) : new[] { (1, 1), (3, 1), (5, 1), (7, 1), (1, 2) }.Aggregate(BigInteger.One, (p, s) => p * Trees(s.Item1, s.Item2));
    }
}
