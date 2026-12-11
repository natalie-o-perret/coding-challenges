public static class Solver
{
    public static long Solve(string source, bool sides)
    {
        string[] rows = source.TrimEnd('\r', '\n').Split('\n').Select(r => r.TrimEnd('\r')).ToArray();
        if (rows[0].Length == 0 || rows.Any(r => r.Length != rows[0].Length)) throw new ArgumentException("Invalid garden");
        var grid = new Dictionary<(int x, int y), char>();
        for (int y = 0; y < rows.Length; y++) for (int x = 0; x < rows[0].Length; x++) grid[(x, y)] = rows[y][x];
        var unseen = grid.Keys.ToHashSet();
        long total = 0;
        while (unseen.Count > 0)
        {
            var seed = unseen.First(); unseen.Remove(seed);
            var region = new HashSet<(int x, int y)> { seed }; var todo = new Stack<(int x, int y)>(); todo.Push(seed);
            while (todo.TryPop(out var p)) foreach (var q in new[] { (p.x + 1, p.y), (p.x - 1, p.y), (p.x, p.y + 1), (p.x, p.y - 1) })
                if (unseen.Contains(q) && grid[q] == grid[seed]) { unseen.Remove(q); region.Add(q); todo.Push(q); }
            long edges = 0, corners = 0;
            foreach (var (x, y) in region)
            {
                foreach (var q in new[] { (x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1) }) if (!region.Contains(q)) edges++;
                foreach (int dx in new[] { -1, 1 }) foreach (int dy in new[] { -1, 1 })
                {
                    bool a = region.Contains((x + dx, y)), b = region.Contains((x, y + dy));
                    if ((!a && !b) || (a && b && !region.Contains((x + dx, y + dy)))) corners++;
                }
            }
            total += region.Count * (sides ? corners : edges);
        }
        return total;
    }
}
