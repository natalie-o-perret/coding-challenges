namespace AoC2022;

public static class Day17
{
    public static long Height(string input, long target, bool accelerate = true, int initialWindow = 32)
    {
        string jets = input.Trim();
        if (jets.Length == 0 || jets.Any(c => c != '<' && c != '>')) throw new FormatException();
        (int x, int y)[][] shapes = [[(0, 0), (1, 0), (2, 0), (3, 0)], [(1, 0), (0, 1), (1, 1), (2, 1), (1, 2)], [(0, 0), (1, 0), (2, 0), (2, 1), (2, 2)], [(0, 0), (0, 1), (0, 2), (0, 3)], [(0, 0), (1, 0), (0, 1), (1, 1)]];
        if (target < 0 || initialWindow <= 0) throw new ArgumentOutOfRangeException();
        var rows = new List<int>(); long skipped = 0, count = 0; int jet = 0, window = initialWindow, minimumQuery = int.MaxValue;
        var queries = new List<int>();
        var seen = new Dictionary<(int, int, string), (long count, int height, int queryIndex)>(); bool jumped = false;
        bool Free(int x, int y)
        {
            minimumQuery = Math.Min(minimumQuery, y);
            return x >= 0 && x < 7 && y >= 0 && (y >= rows.Count || (rows[y] & (1 << x)) == 0);
        }
        while (count < target)
        {
            var shape = shapes[count % 5]; int x = 2, y = rows.Count + 3;
            minimumQuery = int.MaxValue;
            while (true)
            {
                int dx = jets[jet] == '<' ? -1 : 1; jet = (jet + 1) % jets.Length;
                if (shape.All(p => Free(x + p.x + dx, y + p.y))) x += dx;
                if (shape.All(p => Free(x + p.x, y + p.y - 1))) y--;
                else { foreach (var p in shape) { while (rows.Count <= y + p.y) rows.Add(0); rows[y + p.y] |= 1 << (x + p.x); } break; }
            }
            count++;
            queries.Add(minimumQuery);
            // Wait until the physical floor is below the candidate window.
            if (!accelerate || jumped || rows.Count < window) continue;
            var key = ((int)(count % 5), jet, new string(rows.Skip(rows.Count - window).Select(r => (char)r).ToArray()));
            if (seen.TryGetValue(key, out var old))
            {
                int minimum = int.MaxValue;
                for (int i = old.queryIndex; i < queries.Count; i++) minimum = Math.Min(minimum, queries[i]);
                // Every collision query stays above the old cutoff, proving translated repetition.
                if (minimum > old.height - window)
                {
                    long cycles = (target - count) / (count - old.count);
                    count += cycles * (count - old.count);
                    skipped += cycles * (rows.Count - old.height);
                    jumped = true;
                }
                else { window = checked(window * 2); seen.Clear(); }
            }
            else seen[key] = (count, rows.Count, queries.Count);
        }
        return rows.Count + skipped;
    }
    public static long Solve(string input, int part) => Height(input, part == 1 ? 2022 : 1000000000000);
}
