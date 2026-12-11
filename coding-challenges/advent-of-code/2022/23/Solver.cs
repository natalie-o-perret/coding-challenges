namespace AoC2022;

public static class Day23
{
    public static int Solve(string input, int part)
    {
        var rows = input.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        var elves = new HashSet<(int x, int y)>();
        for (int y = 0; y < rows.Length; y++) for (int x = 0; x < rows[y].Length; x++) if (rows[y][x] == '#') elves.Add((x, y)); else if (rows[y][x] != '.') throw new FormatException();
        (int dx, int dy)[] dirs = [(0, -1), (0, 1), (-1, 0), (1, 0)];
        for (int round = 0; ; round++)
        {
            var proposed = new Dictionary<(int, int), List<(int, int)>>();
            foreach (var p in elves)
            {
                bool neighbor = false;
                for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++) if ((dx != 0 || dy != 0) && elves.Contains((p.x + dx, p.y + dy))) neighbor = true;
                if (!neighbor) continue;
                for (int k = 0; k < 4; k++)
                {
                    var d = dirs[(round + k) % 4];
                    bool free = Enumerable.Range(-1, 3).All(o => !elves.Contains((p.x + d.dx + (d.dx == 0 ? o : 0), p.y + d.dy + (d.dy == 0 ? o : 0))));
                    if (!free) continue;
                    var target = (p.x + d.dx, p.y + d.dy);
                    if (!proposed.ContainsKey(target)) proposed[target] = [];
                    proposed[target].Add(p); break;
                }
            }
            int moved = 0;
            foreach (var (target, from) in proposed) if (from.Count == 1) { elves.Remove(from[0]); elves.Add(target); moved++; }
            if (part == 2 && moved == 0) return round + 1;
            if (part == 1 && round == 9) return (elves.Max(p => p.x) - elves.Min(p => p.x) + 1) * (elves.Max(p => p.y) - elves.Min(p => p.y) + 1) - elves.Count;
        }
    }
}
