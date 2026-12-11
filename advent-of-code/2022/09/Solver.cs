namespace AoC2022;

public static class Day09
{
    public static int Solve(string input, int part)
    {
        var rope = new (int x, int y)[part == 1 ? 2 : 10];
        var visited = new HashSet<(int, int)> { (0, 0) };
        foreach (var line in input.Split('\n', StringSplitOptions.RemoveEmptyEntries))
        {
            var d = line[0] switch { 'U' => (0, 1), 'D' => (0, -1), 'L' => (-1, 0), 'R' => (1, 0), _ => throw new FormatException() };
            int steps = int.Parse(line[2..]);
            if (steps < 0) throw new FormatException();
            for (int n = 0; n < steps; n++)
            {
                rope[0] = (rope[0].x + d.Item1, rope[0].y + d.Item2);
                for (int i = 1; i < rope.Length; i++)
                {
                    int dx = rope[i - 1].x - rope[i].x, dy = rope[i - 1].y - rope[i].y;
                    if (Math.Max(Math.Abs(dx), Math.Abs(dy)) > 1) rope[i] = (rope[i].x + Math.Sign(dx), rope[i].y + Math.Sign(dy));
                }
                visited.Add(rope[^1]);
            }
        }
        return visited.Count;
    }
}
