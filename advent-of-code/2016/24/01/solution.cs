using System.Diagnostics;

static int ShortestRoute(string text, bool returnHome)
{
    var grid = text.TrimEnd('\r', '\n').Split('\n').Select(row => row.TrimEnd('\r')).ToArray();
    if (grid.Length == 0 || grid[0].Length == 0 || grid.Any(row => row.Length != grid[0].Length))
        throw new FormatException("Expected a rectangular maze");
    var points = new SortedDictionary<char, (int X, int Y)>();
    for (var y = 0; y < grid.Length; y++)
        for (var x = 0; x < grid[y].Length; x++)
        {
            var cell = grid[y][x];
            if (cell is >= '0' and <= '9')
            {
                if (!points.TryAdd(cell, (x, y))) throw new FormatException("Duplicate numbered location");
            }
            else if (cell != '#' && cell != '.') throw new FormatException("Invalid maze cell");
        }
    if (!points.ContainsKey('0')) throw new FormatException("Missing start");
    var locations = points.Values.ToArray();
    var n = locations.Length;
    var distances = new int[n, n];
    for (var start = 0; start < n; start++)
    {
        var visited = new Dictionary<(int X, int Y), int> { [locations[start]] = 0 };
        var queue = new Queue<(int X, int Y)>();
        queue.Enqueue(locations[start]);
        while (queue.TryDequeue(out var p))
            foreach (var next in new[] { (X: p.X - 1, Y: p.Y), (X: p.X + 1, Y: p.Y), (X: p.X, Y: p.Y - 1), (X: p.X, Y: p.Y + 1) })
                if (next.X >= 0 && next.X < grid[0].Length && next.Y >= 0 && next.Y < grid.Length
                    && grid[next.Y][next.X] != '#' && visited.TryAdd(next, checked(visited[p] + 1)))
                    queue.Enqueue(next);
        for (var target = 0; target < n; target++)
            distances[start, target] = visited.TryGetValue(locations[target], out var d)
                ? d : throw new InvalidOperationException("Unreachable numbered location");
    }
    var full = 1 << n;
    var dp = new int[full, n];
    for (var mask = 0; mask < full; mask++)
        for (var last = 0; last < n; last++) dp[mask, last] = int.MaxValue;
    dp[1, 0] = 0;
    for (var mask = 1; mask < full; mask++)
        for (var last = 0; last < n; last++)
            if (dp[mask, last] != int.MaxValue)
                for (var target = 0; target < n; target++)
                    if ((mask & (1 << target)) == 0)
                    {
                        var next = mask | (1 << target);
                        dp[next, target] = Math.Min(dp[next, target], checked(dp[mask, last] + distances[last, target]));
                    }
    return Enumerable.Range(0, n).Where(last => dp[full - 1, last] != int.MaxValue)
        .Min(last => checked(dp[full - 1, last] + (returnHome ? distances[last, 0] : 0)));
}

const string sample = "###########\n#0.1.....2#\n#.#######.#\n#4.......3#\n###########";
Debug.Assert(ShortestRoute(sample, false) == 14);
Debug.Assert(ShortestRoute(sample, true) == 20);
Debug.Assert(ShortestRoute("0.2", false) == 2);
Debug.Assert(ShortestRoute("0", true) == 0);
Console.WriteLine($"C#: {ShortestRoute(File.ReadAllText("../input.txt"), false)}");
