using System;
using System.Collections.Generic;
using System.Linq;

public static class Day
{
    record struct State(int A, int B, int C, int D, int Keys)
    {
        public int At(int i) => i switch { 0 => A, 1 => B, 2 => C, _ => D };
        public State Move(int i, int p, int key) => new(i == 0 ? p : A, i == 1 ? p : B, i == 2 ? p : C, i == 3 ? p : D, Keys | key);
    }
    public static int Answer(string text, bool part2)
    {
        var rows = text.Trim().Replace("\r", "").Split('\n');
        if (rows.Length == 0 || rows[0].Length == 0 || rows.Any(r => r.Length != rows[0].Length || r.Any(c => c != '#' && c != '.' && c != '@' && !(c >= 'a' && c <= 'z') && !(c >= 'A' && c <= 'Z')))) throw new ArgumentException("Invalid key maze");
        int w = rows[0].Length, h = rows.Length;
        var grid = string.Concat(rows).ToCharArray();
        var starts = Enumerable.Range(0, grid.Length).Where(i => grid[i] == '@').ToArray();
        if (part2 && starts.Length == 1)
        {
            int p = starts[0], x = p % w, y = p / w;
            if (x == 0 || x == w - 1 || y == 0 || y == h - 1) throw new ArgumentException("Cannot split entrance");
            for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++) if (grid[p + dy * w + dx] != '.' && grid[p + dy * w + dx] != '@') throw new ArgumentException("Cannot split entrance");
            foreach (int d in new[] { 0, 1, -1, w, -w }) grid[p + d] = '#';
            starts = new[] { p - w - 1, p - w + 1, p + w - 1, p + w + 1 };
        }
        if (starts.Length != (part2 ? 4 : 1)) throw new ArgumentException("Wrong number of entrances");
        var keys = grid.Where(c => c >= 'a' && c <= 'z').ToArray();
        if (keys.Distinct().Count() != keys.Length) throw new ArgumentException("Duplicate key");
        int goal = keys.Sum(c => 1 << (c - 'a'));
        var cache = new Dictionary<(int, int), List<(int, int, int)>>();
        List<(int, int, int)> Reachable(int start, int held)
        {
            if (cache.TryGetValue((start, held), out var found)) return found;
            found = new(); var q = new Queue<(int, int)>(); var seen = new HashSet<int> { start }; q.Enqueue((start, 0));
            while (q.TryDequeue(out var node))
            {
                var (p, d) = node; int x = p % w, y = p / w;
                foreach (var (nx, ny) in new[] { (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1) })
                {
                    if (nx < 0 || nx >= w || ny < 0 || ny >= h) continue;
                    int target = ny * w + nx; char c = grid[target];
                    if (c == '#' || c >= 'A' && c <= 'Z' && (held & (1 << (c - 'A'))) == 0 || !seen.Add(target)) continue;
                    int key = c >= 'a' && c <= 'z' ? 1 << (c - 'a') : 0;
                    if (key != 0 && (held & key) == 0) found.Add((target, key, d + 1)); else q.Enqueue((target, d + 1));
                }
            }
            cache[(start, held)] = found; return found;
        }
        var start = new State(starts[0], part2 ? starts[1] : 0, part2 ? starts[2] : 0, part2 ? starts[3] : 0, 0);
        var best = new Dictionary<State, int> { { start, 0 } }; var queue = new PriorityQueue<State, int>(); queue.Enqueue(start, 0);
        while (queue.TryDequeue(out var state, out int distance))
        {
            if (best[state] != distance) continue;
            if (state.Keys == goal) return distance;
            for (int robot = 0; robot < starts.Length; robot++) foreach (var (p, key, steps) in Reachable(state.At(robot), state.Keys))
            {
                var next = state.Move(robot, p, key); int cost = distance + steps;
                if (!best.TryGetValue(next, out int old) || cost < old) { best[next] = cost; queue.Enqueue(next, cost); }
            }
        }
        throw new ArgumentException("Unreachable keys");
    }
    public static void Checks()
    {
        if (Answer("#########\n#b.A.@.a#\n#########", false) != 8 || Answer("#######\n#@.a.b#\n#######", false) != 4 || Answer("#######\n#a.#Cd#\n##...##\n##.@.##\n##...##\n#cB#Ab#\n#######", true) != 8 || Answer("###############\n#d.ABC.#.....a#\n######@#@######\n###############\n######@#@######\n#b.....#.....c#\n###############", true) != 24) throw new Exception("Key maze self-check failed");
    }
}
