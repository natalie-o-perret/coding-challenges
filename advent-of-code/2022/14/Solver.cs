namespace AoC2022;

public static class Day14
{
    public static int Solve(string input, int part)
    {
        var filled = new HashSet<(int x, int y)>();
        foreach (var line in input.Split('\n', StringSplitOptions.RemoveEmptyEntries))
        {
            var points = line.Split(" -> ").Select(s => s.Split(',').Select(int.Parse).ToArray()).ToArray();
            foreach (var p in points) filled.Add((p[0], p[1]));
            for (int i = 1; i < points.Length; i++)
            {
                var a = points[i - 1]; var b = points[i];
                if (a[0] != b[0] && a[1] != b[1]) throw new FormatException();
                int x = a[0], y = a[1];
                while (x != b[0] || y != b[1]) { x += Math.Sign(b[0] - x); y += Math.Sign(b[1] - y); filled.Add((x, y)); }
            }
        }
        int floor = filled.Max(p => p.y) + 2, count = 0;
        while (!filled.Contains((500, 0)))
        {
            int x = 500, y = 0;
            while (true)
            {
                if (part == 1 && y >= floor - 1) return count;
                var next = new[] { (x, y + 1), (x - 1, y + 1), (x + 1, y + 1) }.Where(p => p.Item2 < floor && !filled.Contains(p)).ToArray();
                if (next.Length == 0) { filled.Add((x, y)); count++; break; }
                (x, y) = next[0];
            }
        }
        return count;
    }
}
