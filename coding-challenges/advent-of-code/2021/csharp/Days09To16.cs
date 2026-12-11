using System.Numerics;
using System.Text.RegularExpressions;

namespace Advent2021;

public static partial class Puzzles
{
    static IEnumerable<(int X, int Y)> Neighbours(int x, int y, int width, int height)
    {
        if (x > 0) yield return (x - 1, y);
        if (x + 1 < width) yield return (x + 1, y);
        if (y > 0) yield return (x, y - 1);
        if (y + 1 < height) yield return (x, y + 1);
    }

    public static string Day09(string input, int part)
    {
        var grid = Grid(input);
        int h = grid.Length, w = grid[0].Length, risk = 0;
        var lows = new HashSet<(int, int)>();
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
                if (Neighbours(x, y, w, h).All(p => grid[p.Y][p.X] > grid[y][x]))
                {
                    risk += grid[y][x] + 1;
                    lows.Add((x, y));
                }
        if (part == 1) return risk.ToString();
        var owners = new Dictionary<(int, int), (int, int)>();
        for (int height = 0; height < 9; height++)
            for (int y = 0; y < h; y++)
                for (int x = 0; x < w; x++)
                {
                    if (grid[y][x] != height) continue;
                    if (lows.Contains((x, y))) owners[(x, y)] = (x, y);
                    else
                    {
                        var drains = Neighbours(x, y, w, h).Where(p => grid[p.Y][p.X] < height).Select(p => owners[p]).Distinct().ToArray();
                        Require(drains.Length == 1, "Each non-nine location must drain to one low point");
                        owners[(x, y)] = drains[0];
                    }
                }
        var basins = owners.Values.GroupBy(p => p).Select(group => group.Count()).ToArray();
        Require(basins.Length >= 3);
        return basins.OrderDescending().Take(3).Aggregate(BigInteger.One, (n, size) => n * size).ToString();
    }

    public static string Day10(string input, int part)
    {
        const string opens = "([{<", closes = ")]}>";
        int[] penalties = [3, 57, 1197, 25137];
        BigInteger score = 0;
        var completions = new List<BigInteger>();
        foreach (var line in Lines(input))
        {
            Require(line.All(c => opens.Contains(c) || closes.Contains(c)), "Invalid bracket");
            var stack = new Stack<int>();
            bool corrupt = false;
            foreach (char c in line)
            {
                int i = opens.IndexOf(c);
                if (i >= 0) { stack.Push(i); continue; }
                i = closes.IndexOf(c);
                Require(i >= 0, "Invalid bracket");
                if (stack.Count == 0 || stack.Pop() != i)
                {
                    score += penalties[i];
                    corrupt = true;
                    break;
                }
            }
            if (!corrupt && stack.Count > 0)
            {
                BigInteger completion = 0;
                foreach (int i in stack) completion = completion * 5 + i + 1;
                completions.Add(completion);
            }
        }
        if (part == 1) return score.ToString();
        Require(completions.Count > 0 && completions.Count % 2 == 1, "Expected an odd number of incomplete lines");
        completions.Sort();
        return completions[completions.Count / 2].ToString();
    }

    public static string Day11(string input, int part)
    {
        var grid = Grid(input);
        int h = grid.Length, w = grid[0].Length;
        long total = 0;
        var states = new HashSet<string>();
        for (int step = 1; ; step++)
        {
            if (part == 2) Require(states.Add(string.Concat(grid.SelectMany(r => r).Select(n => (char)('0' + n)))), "Octopuses never synchronise");
            var queue = new Queue<(int X, int Y)>();
            var flashed = new HashSet<(int, int)>();
            for (int y = 0; y < h; y++)
                for (int x = 0; x < w; x++)
                    if (++grid[y][x] > 9) queue.Enqueue((x, y));
            while (queue.TryDequeue(out var p))
            {
                if (!flashed.Add(p)) continue;
                for (int y = Math.Max(0, p.Y - 1); y <= Math.Min(h - 1, p.Y + 1); y++)
                    for (int x = Math.Max(0, p.X - 1); x <= Math.Min(w - 1, p.X + 1); x++)
                        if ((x != p.X || y != p.Y) && ++grid[y][x] > 9 && !flashed.Contains((x, y))) queue.Enqueue((x, y));
            }
            foreach (var (x, y) in flashed) grid[y][x] = 0;
            total += flashed.Count;
            if (part == 1 && step == 100) return total.ToString();
            if (part == 2 && flashed.Count == w * h) return step.ToString();
        }
    }

    readonly record struct CaveState(int Cave, BigInteger Seen, bool Twice);

    public static string Day12(string input, int part)
    {
        var edges = Lines(input).Select(l => l.Split('-')).ToArray();
        Require(edges.All(e => e.Length == 2 && e.All(s => Regex.IsMatch(s, @"^(?:[a-z]+|[A-Z]+)$"))));
        var names = edges.SelectMany(e => e).Distinct().ToArray();
        var ids = names.Select((n, i) => (n, i)).ToDictionary(p => p.n, p => p.i);
        Require(ids.ContainsKey("start") && ids.ContainsKey("end"));
        int start = ids["start"], end = ids["end"];
        var adj = names.Select(_ => new HashSet<int>()).ToArray();
        foreach (var e in edges) { adj[ids[e[0]]].Add(ids[e[1]]); adj[ids[e[1]]].Add(ids[e[0]]); }
        var bits = names.Select((n, i) => char.IsLower(n[0]) ? BigInteger.One << i : BigInteger.Zero).ToArray();
        var states = new List<CaveState> { new(start, bits[start], part == 1) };
        var index = new Dictionary<CaveState, int> { [states[0]] = 0 };
        var forward = new List<List<int>>();
        var reverse = new List<List<int>> { new() };
        for (int i = 0; i < states.Count; i++)
        {
            forward.Add(new());
            var s = states[i];
            if (s.Cave == end) continue;
            foreach (int cave in adj[s.Cave])
            {
                if (cave == start) continue;
                bool visited = (s.Seen & bits[cave]) != 0;
                if (visited && s.Twice) continue;
                var next = new CaveState(cave, s.Seen | bits[cave], s.Twice || visited);
                if (!index.TryGetValue(next, out int j))
                {
                    j = states.Count;
                    index[next] = j;
                    states.Add(next);
                    reverse.Add(new());
                }
                forward[i].Add(j);
                reverse[j].Add(i);
            }
        }
        var useful = new HashSet<int>();
        var queue = new Queue<int>(Enumerable.Range(0, states.Count).Where(i => states[i].Cave == end));
        while (queue.TryDequeue(out int i))
            if (useful.Add(i)) foreach (int parent in reverse[i]) queue.Enqueue(parent);
        var indegree = new int[states.Count];
        foreach (int i in useful) foreach (int j in forward[i]) if (useful.Contains(j)) indegree[j]++;
        queue = new Queue<int>(useful.Where(i => indegree[i] == 0));
        var order = new List<int>();
        while (queue.TryDequeue(out int i))
        {
            order.Add(i);
            foreach (int j in forward[i]) if (useful.Contains(j) && --indegree[j] == 0) queue.Enqueue(j);
        }
        Require(order.Count == useful.Count, "Unbounded paths through a big-cave cycle");
        var counts = new BigInteger[states.Count];
        if (useful.Contains(0)) counts[0] = 1;
        foreach (int i in order) foreach (int j in forward[i]) if (useful.Contains(j)) counts[j] += counts[i];
        return Enumerable.Range(0, states.Count).Where(i => states[i].Cave == end).Aggregate(BigInteger.Zero, (n, i) => n + counts[i]).ToString();
    }

    public static string Day13(string input, int part)
    {
        var blocks = Blocks(input);
        Require(blocks.Length == 2);
        var dots = new HashSet<(long X, long Y)>();
        foreach (string line in Lines(blocks[0]))
        {
            Require(Regex.IsMatch(line, @"^-?\d+,-?\d+$"));
            var n = Numbers(line);
            dots.Add((n[0], n[1]));
        }
        foreach (var line in Lines(blocks[1]).Take(part == 1 ? 1 : int.MaxValue))
        {
            var match = Regex.Match(line, @"^fold along ([xy])=(-?\d+)$");
            Require(match.Success);
            bool xAxis = match.Groups[1].Value == "x";
            long crease = long.Parse(match.Groups[2].Value);
            Require(dots.All(p => (xAxis ? p.X : p.Y) != crease), "A dot lies on the fold");
            dots = dots.Select(p => xAxis && p.X > crease ? (2 * crease - p.X, p.Y) : !xAxis && p.Y > crease ? (p.X, 2 * crease - p.Y) : p).ToHashSet();
        }
        if (part == 1) return dots.Count.ToString();
        Require(dots.Count > 0);
        var rows = new List<string>();
        for (long y = dots.Min(p => p.Y); y <= dots.Max(p => p.Y); y++)
        {
            var row = new System.Text.StringBuilder();
            for (long x = dots.Min(p => p.X); x <= dots.Max(p => p.X); x++) row.Append(dots.Contains((x, y)) ? '#' : '.');
            rows.Add(row.ToString());
        }
        return string.Join('\n', rows);
    }

    public static BigInteger Polymer(string input, int steps)
    {
        var blocks = Blocks(input);
        Require(blocks.Length is 1 or 2);
        string template = blocks[0];
        Require(template.Length > 0 && template.All(char.IsLetter));
        var rules = new Dictionary<string, char>();
        if (blocks.Length == 2) foreach (string line in Lines(blocks[1]))
        {
            var match = Regex.Match(line, @"^([A-Za-z]{2}) -> ([A-Za-z])$");
            Require(match.Success && rules.TryAdd(match.Groups[1].Value, match.Groups[2].Value[0]));
        }
        var pairs = new Dictionary<string, BigInteger>();
        for (int i = 1; i < template.Length; i++)
        {
            string pair = template.Substring(i - 1, 2);
            pairs[pair] = pairs.GetValueOrDefault(pair) + 1;
        }
        for (int step = 0; step < steps; step++)
        {
            var next = new Dictionary<string, BigInteger>();
            foreach (var (pair, count) in pairs)
            {
                if (rules.TryGetValue(pair, out char c))
                {
                    string a = $"{pair[0]}{c}", b = $"{c}{pair[1]}";
                    next[a] = next.GetValueOrDefault(a) + count;
                    next[b] = next.GetValueOrDefault(b) + count;
                }
                else next[pair] = next.GetValueOrDefault(pair) + count;
            }
            pairs = next;
        }
        var counts = new Dictionary<char, BigInteger> { [template[0]] = 1 };
        foreach (var (pair, count) in pairs) counts[pair[1]] = counts.GetValueOrDefault(pair[1]) + count;
        return counts.Values.Max() - counts.Values.Min();
    }

    public static string Day14(string input, int part) => Polymer(input, part == 1 ? 10 : 40).ToString();

    public static string Day15(string input, int part)
    {
        var grid = Grid(input, 1);
        int factor = part == 1 ? 1 : 5, h = grid.Length * factor, w = grid[0].Length * factor;
        var distance = new long[h, w];
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) distance[y, x] = long.MaxValue;
        distance[0, 0] = 0;
        var queue = new PriorityQueue<(int X, int Y), long>();
        queue.Enqueue((0, 0), 0);
        while (queue.TryDequeue(out var p, out long cost))
        {
            if (cost != distance[p.Y, p.X]) continue;
            if (p.X == w - 1 && p.Y == h - 1) return cost.ToString();
            foreach (var n in Neighbours(p.X, p.Y, w, h))
            {
                int risk = (grid[n.Y % grid.Length][n.X % grid[0].Length] + n.Y / grid.Length + n.X / grid[0].Length - 1) % 9 + 1;
                long next = cost + risk;
                if (next >= distance[n.Y, n.X]) continue;
                distance[n.Y, n.X] = next;
                queue.Enqueue(n, next);
            }
        }
        throw new ArgumentException("No path");
    }

    public static string Day16(string input, int part)
    {
        string hex = input.Trim();
        Require(hex.Length > 0 && hex.All(Uri.IsHexDigit));
        string bits = string.Concat(hex.Select(c => Convert.ToString(Convert.ToInt32(c.ToString(), 16), 2).PadLeft(4, '0')));
        int position = 0;
        int Read(int n, int limit)
        {
            Require(n <= limit - position, "Truncated packet");
            int result = Convert.ToInt32(bits.Substring(position, n), 2);
            position += n;
            return result;
        }
        (BigInteger Version, BigInteger Value) Packet(int limit)
        {
            BigInteger version = Read(3, limit);
            int type = Read(3, limit);
            if (type == 4)
            {
                BigInteger literal = 0;
                int group;
                do { group = Read(5, limit); literal = literal * 16 + (group & 15); } while ((group & 16) != 0);
                return (version, literal);
            }
            var values = new List<BigInteger>();
            if (Read(1, limit) == 0)
            {
                int length = Read(15, limit), end = position + length;
                Require(end <= limit, "Subpacket length exceeds packet");
                while (position < end) { var p = Packet(end); version += p.Version; values.Add(p.Value); }
                Require(position == end);
            }
            else
            {
                int count = Read(11, limit);
                for (int i = 0; i < count; i++) { var p = Packet(limit); version += p.Version; values.Add(p.Value); }
            }
            Require(type is >= 0 and <= 7 && (type >= 5 ? values.Count == 2 : values.Count > 0), "Invalid operator arity");
            BigInteger value = type switch
            {
                0 => values.Aggregate(BigInteger.Zero, (a, b) => a + b),
                1 => values.Aggregate(BigInteger.One, (a, b) => a * b),
                2 => values.Min(),
                3 => values.Max(),
                5 => values[0] > values[1] ? 1 : 0,
                6 => values[0] < values[1] ? 1 : 0,
                7 => values[0] == values[1] ? 1 : 0,
                _ => throw new ArgumentException("Unknown packet type")
            };
            return (version, value);
        }
        var packet = Packet(bits.Length);
        Require(bits[position..].All(c => c == '0'), "Nonzero trailing packet data");
        return (part == 1 ? packet.Version : packet.Value).ToString();
    }
}
