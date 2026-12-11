public static class Solver
{
    public static long Solve(string source, bool wide)
    {
        var parts = source.Replace("\r\n", "\n").Trim().Split("\n\n", 2);
        if (parts.Length != 2) throw new ArgumentException("Expected warehouse and moves");
        var rows = parts[0].Split('\n');
        if (rows[0].Length == 0 || rows.Any(r => r.Length != rows[0].Length || r.Any(c => !"#.@O".Contains(c)))) throw new ArgumentException("Invalid warehouse");
        int scale = wide ? 2 : 1;
        var walls = new HashSet<(int x, int y)>(); var boxes = new HashSet<(int x, int y)>(); var players = new List<(int x, int y)>();
        for (int y = 0; y < rows.Length; y++) for (int x = 0; x < rows[y].Length; x++)
        {
            char c = rows[y][x];
            if ((x == 0 || y == 0 || x == rows[y].Length - 1 || y == rows.Length - 1) && c != '#') throw new ArgumentException("Warehouse must be enclosed");
            if (c == '#') for (int i = 0; i < scale; i++) walls.Add((x * scale + i, y));
            else if (c == 'O') boxes.Add((x * scale, y));
            else if (c == '@') players.Add((x * scale, y));
        }
        if (players.Count != 1) throw new ArgumentException("Expected one robot");
        var player = players[0];
        foreach (char c in parts[1].Where(c => !char.IsWhiteSpace(c)))
        {
            var (dx, dy) = c switch { '<' => (-1, 0), '>' => (1, 0), '^' => (0, -1), 'v' => (0, 1), _ => throw new ArgumentException("Invalid move") };
            var target = (player.x + dx, player.y + dy); var todo = new Stack<(int x, int y)>(); todo.Push(target);
            var moving = new HashSet<(int x, int y)>(); bool blocked = false;
            while (todo.TryPop(out var p))
            {
                if (walls.Contains(p)) { blocked = true; break; }
                var box = p;
                if (!boxes.Contains(box)) { box.x--; if (!wide || !boxes.Contains(box)) continue; }
                if (!moving.Add(box)) continue;
                for (int i = 0; i < scale; i++)
                {
                    var dest = (x: box.x + i + dx, y: box.y + dy);
                    if (!(dest.y == box.y && dest.x >= box.x && dest.x < box.x + scale)) todo.Push(dest);
                }
            }
            if (!blocked) { boxes.ExceptWith(moving); boxes.UnionWith(moving.Select(p => (p.x + dx, p.y + dy))); player = target; }
        }
        return boxes.Sum(p => (long)p.y * 100 + p.x);
    }
}
