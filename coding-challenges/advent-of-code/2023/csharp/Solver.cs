using System.Numerics;
using System.Text.Json;
using System.Text.RegularExpressions;

namespace Aoc2023;

public static class Solver
{
    static readonly (int X, int Y)[] Dirs = [(1, 0), (0, 1), (-1, 0), (0, -1)];
    static long[] Nums(string s) => Regex.Matches(s, @"-?\d+").Select(m => long.Parse(m.Value)).ToArray();
    static string[] Lines(string s) => s.Trim('\n').Split('\n');
    static string[] Grid(string s)
    {
        var g = Lines(s);
        if (g.Length == 0 || g[0].Length == 0 || g.Any(r => r.Length != g[0].Length)) throw new FormatException("Ragged grid");
        return g;
    }
    static void Require(bool condition, string message = "Invalid input")
    {
        if (!condition) throw new InvalidOperationException(message);
    }
    public static string Solve(int day, int part, string input)
    {
        var s = input.Replace("\r\n", "\n").Trim('\n');
        return day switch
        {
            1 => Calibration(s, part).ToString(), 2 => Cubes(s, part).ToString(),
            3 => Schematic(s, part).ToString(), 4 => Cards(s, part).ToString(),
            5 => Almanac(s, part).ToString(), 6 => Races(s, part).ToString(),
            7 => Camel(s, part).ToString(), 8 => Desert(s, part).ToString(),
            9 => History(s, part).ToString(), 10 => Pipes(s, part).ToString(),
            11 => Galaxies(s, part).ToString(), 12 => Springs(s, part).ToString(),
            13 => Mirrors(s, part).ToString(), 14 => Rocks(s, part).ToString(),
            15 => Lenses(s, part).ToString(), 16 => Beams(s, part).ToString(),
            17 => Crucible(s, part).ToString(), 18 => Lagoon(s, part).ToString(),
            19 => Workflows(s, part).ToString(), 20 => Pulses(s, part).ToString(),
            21 => Garden(s, part == 1 ? 64 : 26501365, part == 2).ToString(),
            22 => Bricks(s, part).ToString(), 23 => Hike(s, part).ToString(),
            24 => (part == 1 ? Intersections(s, 200000000000000, 400000000000000) : Rock(s)).ToString(),
            25 when part == 1 => Cut(s).ToString(), _ => throw new ArgumentOutOfRangeException(nameof(day))
        };
    }
    public static void Check(int day, int part)
    {
        using var data = JsonDocument.Parse(File.ReadAllText("../../examples.json"));
        var f = data.RootElement.EnumerateArray().First(f => f.GetProperty("day").GetInt32() == day);
        Require(Solve(day, part, f.GetProperty("input").GetString()!) == f.GetProperty("answers")[part - 1].ToString(), "Example assertion failed");
        if (day == 21)
        {
            Require(Garden("S.#\n#..\n.#.", 201, true) == 202);
            Require(Garden("###\n#S#\n###", 202, true) == 0);
        }
    }
    static long Calibration(string s, int part)
    {
        string[] words = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"];
        long total = 0;
        foreach (var line in Lines(s))
        {
            var digits = new List<int>();
            for (int i = 0; i < line.Length; i++)
            {
                if (line[i] is >= '0' and <= '9') digits.Add(line[i] - '0');
                else if (part == 2)
                    for (int n = 1; n < words.Length; n++) if (line.AsSpan(i).StartsWith(words[n])) digits.Add(n);
            }
            Require(digits.Count > 0);
            total += 10 * digits[0] + digits[^1];
        }
        return total;
    }
    static long Cubes(string s, int part)
    {
        long total = 0;
        foreach (var line in Lines(s))
        {
            var halves = line.Split(':');
            long[] max = [0, 0, 0], limits = [12, 13, 14];
            foreach (var draw in halves[1].Split(';'))
            {
                long[] counts = [0, 0, 0];
                foreach (var raw in draw.Split(','))
                {
                    var item = raw.Split(' ', StringSplitOptions.RemoveEmptyEntries);
                    int c = Array.IndexOf(new[] { "red", "green", "blue" }, item[1]);
                    Require(c >= 0 && long.Parse(item[0]) >= 0);
                    counts[c] += long.Parse(item[0]);
                }
                for (int i = 0; i < 3; i++) max[i] = Math.Max(max[i], counts[i]);
            }
            total += part == 1 ? (Enumerable.Range(0, 3).All(i => max[i] <= limits[i]) ? Nums(halves[0])[0] : 0) : max[0] * max[1] * max[2];
        }
        return total;
    }
    static long Schematic(string s, int part)
    {
        var g = Grid(s);
        var gears = new Dictionary<(int, int), List<long>>();
        long total = 0;
        for (int y = 0; y < g.Length; y++) foreach (Match m in Regex.Matches(g[y], @"\d+"))
        {
            long value = long.Parse(m.Value);
            var symbols = new HashSet<(int, int)>();
            for (int yy = Math.Max(0, y - 1); yy < Math.Min(g.Length, y + 2); yy++)
                for (int x = Math.Max(0, m.Index - 1); x < Math.Min(g[0].Length, m.Index + m.Length + 1); x++)
                    if (g[yy][x] != '.' && !char.IsAsciiDigit(g[yy][x])) symbols.Add((x, yy));
            if (symbols.Count > 0) total += value;
            foreach (var p in symbols)
            {
                if (!gears.ContainsKey(p)) gears[p] = [];
                gears[p].Add(value);
            }
        }
        return part == 1 ? total : gears.Where(kv => g[kv.Key.Item2][kv.Key.Item1] == '*' && kv.Value.Count == 2).Sum(kv => kv.Value[0] * kv.Value[1]);
    }
    static long Cards(string s, int part)
    {
        var lines = Lines(s);
        var copies = Enumerable.Repeat(1L, lines.Length).ToArray();
        long total = 0;
        for (int i = 0; i < lines.Length; i++)
        {
            var halves = lines[i].Split(':')[1].Split('|');
            int n = Nums(halves[0]).Intersect(Nums(halves[1])).Count();
            if (n > 0) total += checked((long)BigInteger.Pow(2, n - 1));
            for (int j = i + 1; j < Math.Min(lines.Length, i + n + 1); j++) copies[j] += copies[i];
        }
        return part == 1 ? total : copies.Sum();
    }
    static long Almanac(string s, int part)
    {
        var blocks = s.Split("\n\n");
        var seeds = Nums(blocks[0]);
        var ranges = new List<(long Lo, long Hi)>();
        Require(part == 1 || seeds.Length % 2 == 0);
        for (int i = 0; i < seeds.Length; i += part == 1 ? 1 : 2)
            if (part == 1 || seeds[i + 1] > 0) ranges.Add((seeds[i], seeds[i] + (part == 1 ? 1 : seeds[i + 1])));
        foreach (var block in blocks.Skip(1))
        {
            var rules = Lines(block).Skip(1).Select(Nums).ToArray();
            var result = new List<(long Lo, long Hi)>();
            foreach (var range in ranges)
            {
                var pending = new List<(long Lo, long Hi)> { range };
                foreach (var r in rules)
                {
                    var rest = new List<(long Lo, long Hi)>();
                    foreach (var (a, b) in pending)
                    {
                        long x = Math.Max(a, r[1]), y = Math.Min(b, r[1] + r[2]);
                        if (x >= y) rest.Add((a, b));
                        else
                        {
                            result.Add((x + r[0] - r[1], y + r[0] - r[1]));
                            if (a < x) rest.Add((a, x));
                            if (y < b) rest.Add((y, b));
                        }
                    }
                    pending = rest;
                }
                result.AddRange(pending);
            }
            ranges = result;
        }
        return ranges.Min(r => r.Lo);
    }
    static BigInteger Races(string s, int part)
    {
        var values = Lines(s).Select(l => part == 1 ? Nums(l).Select(v => new BigInteger(v)).ToArray() : [BigInteger.Parse(string.Concat(Regex.Matches(l, @"\d+").Select(m => m.Value)))]).ToArray();
        Require(values.Length == 2 && values[0].Length == values[1].Length);
        BigInteger total = 1;
        for (int i = 0; i < values[0].Length; i++)
        {
            BigInteger t = values[0][i], d = values[1][i], lo = 0, hi = t / 2 + 1;
            while (lo < hi)
            {
                var m = (lo + hi) / 2;
                if (m * (t - m) > d) hi = m; else lo = m + 1;
            }
            total *= BigInteger.Max(0, t - 2 * lo + 1);
        }
        return total;
    }
    static long Camel(string s, int part)
    {
        string order = part == 1 ? "23456789TJQKA" : "J23456789TQKA";
        var hands = new List<(string Key, long Bid)>();
        foreach (var line in Lines(s))
        {
            var fields = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
            var hand = fields[0];
            Require(hand.Length == 5 && hand.All(order.Contains));
            int jokers = part == 2 ? hand.Count(c => c == 'J') : 0;
            var groups = hand.Where(c => part == 1 || c != 'J').GroupBy(c => c).Select(g => g.Count()).OrderDescending().ToList();
            if (groups.Count == 0) groups.Add(0);
            groups[0] += jokers;
            string key = string.Concat(groups.Select(n => (char)('0' + n))).PadRight(5, '0') + string.Concat(hand.Select(c => (char)('A' + order.IndexOf(c))));
            hands.Add((key, long.Parse(fields[1])));
        }
        return hands.OrderBy(h => h.Key, StringComparer.Ordinal).Select((h, i) => (i + 1) * h.Bid).Sum();
    }
    static (BigInteger A, BigInteger M)? Crt(BigInteger a, BigInteger m, BigInteger b, BigInteger n)
    {
        BigInteger g = BigInteger.GreatestCommonDivisor(m, n);
        if ((b - a) % g != 0) return null;
        BigInteger q = n / g, oldR = m / g, r = q, oldS = 1, ss = 0;
        while (r != 0)
        {
            var d = oldR / r;
            (oldR, r) = (r, oldR - d * r);
            (oldS, ss) = (ss, oldS - d * ss);
        }
        BigInteger modulus = m * q, value = a + m * (((b - a) / g * oldS % q + q) % q);
        return ((value % modulus + modulus) % modulus, modulus);
    }
    static BigInteger AtLeast(BigInteger a, BigInteger m, BigInteger minimum) => a >= minimum ? a : a + (minimum - a + m - 1) / m * m;
    static BigInteger Desert(string s, int part)
    {
        var lines = Lines(s);
        var steps = lines[0];
        Require(steps.Length > 0 && steps.All(c => c is 'L' or 'R'));
        var graph = new Dictionary<string, string[]>();
        foreach (var l in lines.Skip(1).Where(l => l.Length > 0))
        {
            var n = Regex.Matches(l, "[A-Za-z0-9]+").Select(m => m.Value).ToArray();
            Require(n.Length == 3);
            graph[n[0]] = [n[1], n[2]];
        }
        var cycles = new List<(int Mu, int Period, HashSet<int> Hits)>();
        foreach (var start in part == 1 ? new[] { "AAA" } : graph.Keys.Where(k => k.EndsWith('A')))
        {
            var seen = new Dictionary<(string, int), int>();
            var hits = new HashSet<int>();
            string node = start;
            int t = 0;
            while (!seen.ContainsKey((node, t % steps.Length)))
            {
                seen[(node, t % steps.Length)] = t;
                if (part == 1 ? node == "ZZZ" : node.EndsWith('Z')) hits.Add(t);
                node = graph[node][steps[t % steps.Length] == 'R' ? 1 : 0];
                t++;
            }
            int mu = seen[(node, t % steps.Length)];
            cycles.Add((mu, t - mu, hits));
        }
        int threshold = cycles.Max(c => c.Mu);
        for (int t = 0; t < threshold; t++) if (cycles.All(c => t < c.Mu ? c.Hits.Contains(t) : c.Hits.Any(h => h >= c.Mu && (t - h) % c.Period == 0))) return t;
        var candidates = new HashSet<(BigInteger A, BigInteger M)> { (0, 1) };
        foreach (var c in cycles)
        {
            var next = new HashSet<(BigInteger, BigInteger)>();
            foreach (var (a, m) in candidates) foreach (int h in c.Hits.Where(h => h >= c.Mu))
                if (Crt(a, m, h % c.Period, c.Period) is { } pair) next.Add(pair);
            candidates = next;
        }
        Require(candidates.Count > 0, "Destination unreachable");
        return candidates.Min(c => AtLeast(c.A, c.M, threshold));
    }
    static long History(string s, int part)
    {
        long total = 0;
        foreach (var line in Lines(s))
        {
            var row = Nums(line);
            if (part == 2) Array.Reverse(row);
            while (row.Length > 0)
            {
                total += row[^1];
                row = row.Zip(row.Skip(1), (a, b) => b - a).ToArray();
            }
        }
        return total;
    }
    static long Pipes(string s, int part)
    {
        var g = Grid(s);
        var pipes = new Dictionary<char, int[]> { ['|'] = [1, 3], ['-'] = [0, 2], ['L'] = [0, 3], ['J'] = [2, 3], ['7'] = [1, 2], ['F'] = [0, 1] };
        var starts = (from y in Enumerable.Range(0, g.Length) from x in Enumerable.Range(0, g[0].Length) where g[y][x] == 'S' select (X: x, Y: y)).ToArray();
        Require(starts.Length == 1);
        var start = starts[0];
        var connections = Enumerable.Range(0, 4).Where(d =>
        {
            int x = start.X + Dirs[d].X, y = start.Y + Dirs[d].Y;
            return x >= 0 && x < g[0].Length && y >= 0 && y < g.Length && pipes.TryGetValue(g[y][x], out var exits) && exits.Contains((d + 2) % 4);
        }).ToArray();
        Require(connections.Length == 2);
        var path = new List<(int X, int Y)> { start };
        var seen = new HashSet<(int, int)> { start };
        var current = start;
        (int X, int Y)? previous = null;
        while (true)
        {
            var exits = current == start ? connections : pipes[g[current.Y][current.X]];
            var next = exits.Select(d => (X: current.X + Dirs[d].X, Y: current.Y + Dirs[d].Y)).First(p => p != previous);
            if (next == start) break;
            Require(seen.Add(next), "Pipe does not close");
            previous = current; current = next; path.Add(current);
        }
        long area = 0;
        for (int i = 0; i < path.Count; i++) area += (long)path[i].X * path[(i + 1) % path.Count].Y - (long)path[i].Y * path[(i + 1) % path.Count].X;
        return part == 1 ? path.Count / 2 : (Math.Abs(area) - path.Count + 2) / 2;
    }
    static long Galaxies(string s, int part)
    {
        var g = Grid(s);
        var ey = Enumerable.Range(0, g.Length).Where(y => !g[y].Contains('#')).ToArray();
        var ex = Enumerable.Range(0, g[0].Length).Where(x => g.All(r => r[x] != '#')).ToArray();
        long scale = part == 1 ? 1 : 999999;
        var points = (from y in Enumerable.Range(0, g.Length) from x in Enumerable.Range(0, g[0].Length) where g[y][x] == '#' select (X: x + scale * ex.Count(e => e < x), Y: y + scale * ey.Count(e => e < y))).ToArray();
        long total = 0;
        for (int i = 0; i < points.Length; i++) for (int j = i + 1; j < points.Length; j++) total += Math.Abs(points[i].X - points[j].X) + Math.Abs(points[i].Y - points[j].Y);
        return total;
    }
    static BigInteger Springs(string s, int part)
    {
        BigInteger total = 0;
        foreach (var line in Lines(s))
        {
            var fields = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
            int n = part == 1 ? 1 : 5;
            string pattern = string.Join('?', Enumerable.Repeat(fields[0], n));
            int[] groups = Enumerable.Range(0, n).SelectMany(_ => Nums(fields[1]).Select(v => checked((int)v))).ToArray();
            Require(pattern.All(c => ".#?".Contains(c)) && groups.All(v => v > 0));
            var memo = new Dictionary<(int, int, int), BigInteger>();
            BigInteger Visit(int i, int j, int run)
            {
                if (i == pattern.Length) return (j == groups.Length && run == 0) || (j == groups.Length - 1 && run == groups[j]) ? 1 : 0;
                var key = (i, j, run);
                if (memo.TryGetValue(key, out var value)) return value;
                BigInteger answer = 0;
                if (pattern[i] is '.' or '?')
                {
                    if (run == 0) answer += Visit(i + 1, j, 0);
                    else if (j < groups.Length && run == groups[j]) answer += Visit(i + 1, j + 1, 0);
                }
                if (pattern[i] is '#' or '?' && j < groups.Length && run < groups[j]) answer += Visit(i + 1, j, run + 1);
                return memo[key] = answer;
            }
            total += Visit(0, 0, 0);
        }
        return total;
    }
    static long Mirrors(string s, int part)
    {
        long total = 0;
        foreach (var block in s.Split("\n\n"))
        {
            var rows = Grid(block);
            var cols = Enumerable.Range(0, rows[0].Length).Select(x => new string(rows.Select(r => r[x]).ToArray())).ToArray();
            var found = new List<int>();
            foreach (var (data, factor) in new[] { (rows, 100), (cols, 1) })
                for (int split = 1; split < data.Length; split++)
                {
                    int wrong = 0;
                    for (int a = split - 1, b = split; a >= 0 && b < data.Length; a--, b++) wrong += data[a].Zip(data[b]).Count(p => p.First != p.Second);
                    if (wrong == part - 1) found.Add(split * factor);
                }
            Require(found.Count == 1, "Ambiguous reflection"); total += found[0];
        }
        return total;
    }
    static long Rocks(string s, int part)
    {
        var g = Grid(s).Select(r => r.ToCharArray()).ToArray();
        void Tilt(int d)
        {
            var (dx, dy) = Dirs[d];
            for (int iy = 0; iy < g.Length; iy++) for (int ix = 0; ix < g[0].Length; ix++)
            {
                int y = dy > 0 ? g.Length - 1 - iy : iy, x = dx > 0 ? g[0].Length - 1 - ix : ix;
                if (g[y][x] != 'O') continue;
                int xx = x, yy = y;
                while (xx + dx >= 0 && xx + dx < g[0].Length && yy + dy >= 0 && yy + dy < g.Length && g[yy + dy][xx + dx] == '.') { xx += dx; yy += dy; }
                g[y][x] = '.'; g[yy][xx] = 'O';
            }
        }
        if (part == 1) Tilt(3);
        else
        {
            var seen = new Dictionary<string, long>();
            long t = 0;
            while (t < 1000000000)
            {
                string state = string.Concat(g.Select(r => new string(r)));
                if (seen.TryGetValue(state, out long old))
                {
                    long skip = (1000000000 - t) / (t - old);
                    if (skip > 0) { t += skip * (t - old); continue; }
                }
                seen[state] = t;
                foreach (int d in new[] { 3, 2, 1, 0 }) Tilt(d);
                t++;
            }
        }
        return g.Select((r, y) => (long)(g.Length - y) * r.Count(c => c == 'O')).Sum();
    }
    static int Hash(string s) => s.Aggregate(0, (v, c) => (v + c) * 17 % 256);
    static long Lenses(string s, int part)
    {
        var instructions = s.Trim().Split(',');
        if (part == 1) return instructions.Sum(v => (long)Hash(v));
        var boxes = Enumerable.Range(0, 256).Select(_ => new List<(string Label, int Focal)>()).ToArray();
        foreach (var raw in instructions)
        {
            var m = Regex.Match(raw, @"^([a-z]+)(-|=\d+)$"); Require(m.Success);
            string label = m.Groups[1].Value, operation = m.Groups[2].Value;
            var box = boxes[Hash(label)];
            int index = box.FindIndex(v => v.Label == label);
            if (operation == "-") { if (index >= 0) box.RemoveAt(index); }
            else if (index >= 0) box[index] = (label, int.Parse(operation[1..]));
            else box.Add((label, int.Parse(operation[1..])));
        }
        return boxes.Select((box, i) => box.Select((v, j) => (long)(i + 1) * (j + 1) * v.Focal).Sum()).Sum();
    }
    static long Beams(string s, int part)
    {
        var g = Grid(s);
        int Beam((int X, int Y, int D) start)
        {
            var stack = new Stack<(int X, int Y, int D)>(); stack.Push(start);
            var seen = new HashSet<(int X, int Y, int D)>();
            while (stack.TryPop(out var p))
            {
                var (x, y, d) = p;
                if (x < 0 || y < 0 || x >= g[0].Length || y >= g.Length || !seen.Add(p)) continue;
                int[] exits = g[y][x] switch { '/' => [3 - d], '\\' => [d ^ 1], '|' when d % 2 == 0 => [1, 3], '-' when d % 2 == 1 => [0, 2], '.' or '|' or '-' => [d], _ => throw new FormatException("Invalid mirror") };
                foreach (int nd in exits) stack.Push((x + Dirs[nd].X, y + Dirs[nd].Y, nd));
            }
            return seen.Select(p => (p.X, p.Y)).Distinct().Count();
        }
        if (part == 1) return Beam((0, 0, 0));
        return Enumerable.Range(0, g[0].Length).SelectMany(x => new[] { (x, 0, 1), (x, g.Length - 1, 3) }).Concat(Enumerable.Range(0, g.Length).SelectMany(y => new[] { (0, y, 0), (g[0].Length - 1, y, 2) })).Max(Beam);
    }
    static long Crucible(string s, int part)
    {
        var g = Grid(s); Require(g.All(r => r.All(char.IsAsciiDigit)));
        int min = part == 1 ? 1 : 4, max = part == 1 ? 3 : 10;
        var queue = new PriorityQueue<(int X, int Y, int D, int Run), long>();
        var best = new Dictionary<(int, int, int, int), long> { [(0, 0, -1, 0)] = 0 };
        queue.Enqueue((0, 0, -1, 0), 0);
        while (queue.TryDequeue(out var p, out long cost))
        {
            if (best[p] != cost) continue;
            var (x, y, d, run) = p;
            if (x == g[0].Length - 1 && y == g.Length - 1 && (d == -1 || run >= min)) return cost;
            for (int nd = 0; nd < 4; nd++)
            {
                if (d >= 0 && (nd == (d + 2) % 4 || nd != d && run < min)) continue;
                int nr = nd == d ? run + 1 : 1, xx = x + Dirs[nd].X, yy = y + Dirs[nd].Y;
                if (nr > max || xx < 0 || yy < 0 || xx >= g[0].Length || yy >= g.Length) continue;
                long nc = cost + g[yy][xx] - '0'; var key = (xx, yy, nd, nr);
                if (!best.TryGetValue(key, out long old) || nc < old) { best[key] = nc; queue.Enqueue(key, nc); }
            }
        }
        throw new InvalidOperationException("No legal crucible path");
    }
    static BigInteger Lagoon(string s, int part)
    {
        BigInteger x = 0, y = 0, area = 0, boundary = 0;
        foreach (var line in Lines(s))
        {
            var f = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
            int d = part == 1 ? "RDLU".IndexOf(f[0]) : int.Parse(f[2][7].ToString());
            BigInteger n = part == 1 ? BigInteger.Parse(f[1]) : Convert.ToInt64(f[2].Substring(2, 5), 16);
            Require(d is >= 0 and < 4 && n >= 0);
            BigInteger xx = x + Dirs[d].X * n, yy = y + Dirs[d].Y * n;
            area += x * yy - y * xx; boundary += n; x = xx; y = yy;
        }
        Require(x == 0 && y == 0, "Trench not closed");
        return (BigInteger.Abs(area) + boundary) / 2 + 1;
    }
    record Rule(int Index, char Op, int N, string Dest);
    static BigInteger Workflows(string s, int part)
    {
        var blocks = s.Split("\n\n");
        var rules = new Dictionary<string, Rule[]>();
        foreach (var line in Lines(blocks[0]))
        {
            int brace = line.IndexOf('{');
            rules[line[..brace]] = line[(brace + 1)..^1].Split(',').Select(raw =>
            {
                var f = raw.Split(':');
                return f.Length == 1 ? new Rule(-1, ' ', 0, raw) : new Rule("xmas".IndexOf(f[0][0]), f[0][1], int.Parse(f[0][2..]), f[1]);
            }).ToArray();
            Require(rules[line[..brace]][^1].Index == -1);
        }
        if (part == 1)
        {
            long total = 0;
            foreach (var line in Lines(blocks[1]))
            {
                var values = Regex.Matches(line, @"([xmas])=(\d+)").ToDictionary(m => m.Groups[1].Value[0], m => int.Parse(m.Groups[2].Value));
                string node = "in"; var seen = new HashSet<string>();
                while (node != "A" && node != "R" && seen.Add(node)) node = rules[node].First(r => r.Index < 0 || (r.Op == '<' ? values["xmas"[r.Index]] < r.N : values["xmas"[r.Index]] > r.N)).Dest;
                if (node == "A") total += values.Values.Sum();
            }
            return total;
        }
        var active = new HashSet<string>(); var memo = new Dictionary<string, BigInteger>();
        BigInteger Count(string node, (int Lo, int Hi)[] bounds)
        {
            if (node == "R") return 0;
            if (node == "A") return bounds.Aggregate(BigInteger.One, (v, b) => v * (b.Hi - b.Lo));
            string key = node + ":" + string.Join(',', bounds.SelectMany(b => new[] { b.Lo, b.Hi }));
            if (memo.TryGetValue(key, out var known)) return known;
            if (!active.Add(key)) return 0;
            BigInteger total = 0; var remaining = bounds.ToArray();
            foreach (var r in rules[node])
            {
                if (r.Index < 0) { total += Count(r.Dest, remaining); break; }
                var (lo, hi) = remaining[r.Index];
                var yes = r.Op == '<' ? (lo, Math.Min(hi, r.N)) : (Math.Max(lo, r.N + 1), hi);
                var no = r.Op == '<' ? (Math.Max(lo, r.N), hi) : (lo, Math.Min(hi, r.N + 1));
                if (yes.Item1 < yes.Item2) { var branch = remaining.ToArray(); branch[r.Index] = yes; total += Count(r.Dest, branch); }
                if (no.Item1 >= no.Item2) break;
                remaining[r.Index] = no;
            }
            active.Remove(key); return memo[key] = total;
        }
        return Count("in", Enumerable.Repeat((1, 4001), 4).ToArray());
    }
    record Module(char Kind, string[] Dest);
    record Pulse(string Source, string Dest, bool High, int[] Path);
    record Event(int[] Path, bool High);
    record PulseRow(bool Last, List<Event> Events);
    record Cycle(int Mu, int Period, List<PulseRow> Rows);
    sealed class Circuit(Dictionary<string, Module> network)
    {
        public readonly Dictionary<string, bool> Flips = network.Where(kv => kv.Value.Kind == '%').ToDictionary(kv => kv.Key, _ => false);
        public readonly Dictionary<string, Dictionary<string, bool>> Memory = network.Where(kv => kv.Value.Kind == '&').ToDictionary(kv => kv.Key, kv => network.Where(p => p.Value.Dest.Contains(kv.Key)).ToDictionary(p => p.Key, _ => false));
        public string Key() => string.Join(',', Flips.OrderBy(kv => kv.Key).Select(kv => kv.Value ? '1' : '0')) + ":" + string.Join(',', Memory.OrderBy(kv => kv.Key).SelectMany(kv => kv.Value.OrderBy(p => p.Key).Select(p => p.Value ? '1' : '0')));
        public (long Low, long High, bool Rx, List<Event> Events) Press(HashSet<string>? allowed = null, string? gate = null)
        {
            var queue = new Queue<Pulse>(); queue.Enqueue(new("button", "broadcaster", false, []));
            long low = 0, highs = 0; bool rx = false; var events = new List<Event>();
            while (queue.TryDequeue(out var pulse))
            {
                bool high = pulse.High; string name = pulse.Dest;
                if (high) highs++; else low++;
                rx |= name == "rx" && !high;
                if (name == gate) { events.Add(new(pulse.Path, high)); continue; }
                if (!network.TryGetValue(name, out var module) || allowed != null && name != "broadcaster" && !allowed.Contains(name)) continue;
                if (module.Kind == '%') { if (high) continue; high = Flips[name] = !Flips[name]; }
                else if (module.Kind == '&') { Memory[name][pulse.Source] = high; high = !Memory[name].Values.All(v => v); }
                for (int i = 0; i < module.Dest.Length; i++)
                    if (allowed == null || allowed.Contains(module.Dest[i]) || module.Dest[i] == gate) queue.Enqueue(new(name, module.Dest[i], high, [.. pulse.Path, i]));
            }
            return (low, highs, rx, events);
        }
    }
    static int PathCompare(int[] a, int[] b)
    {
        if (a.Length != b.Length) return a.Length.CompareTo(b.Length);
        for (int i = 0; i < a.Length; i++) if (a[i] != b[i]) return a[i].CompareTo(b[i]);
        return 0;
    }
    static List<Cycle>? Branches(Dictionary<string, Module> network)
    {
        var parents = network.Keys.Where(n => network[n].Dest.Contains("rx")).ToArray();
        if (parents.Length != 1 || network[parents[0]].Kind != '&') return null;
        string gate = parents[0]; var sources = network.Keys.Where(n => network[n].Dest.Contains(gate)).ToArray();
        if (sources.Length == 0 || sources.Contains("broadcaster") || network.Values.Any(m => m.Dest.Contains("broadcaster"))) return null;
        var used = new HashSet<string>(); var branches = new List<HashSet<string>>();
        foreach (var source in sources)
        {
            var branch = new HashSet<string>(); var stack = new Stack<string>(); stack.Push(source);
            while (stack.TryPop(out string? node))
            {
                if (node == "broadcaster" || !branch.Add(node)) continue;
                if (node == gate) return null;
                foreach (string p in network.Keys.Where(n => network[n].Dest.Contains(node))) stack.Push(p);
            }
            if (used.Overlaps(branch)) return null;
            used.UnionWith(branch); branches.Add(branch);
        }
        var cycles = new List<Cycle>();
        foreach (var branch in branches)
        {
            var circuit = new Circuit(network); var seen = new Dictionary<string, int>(); var rows = new List<PulseRow>(); bool last = false;
            string Key() => circuit.Key() + last;
            while (!seen.ContainsKey(Key()))
            {
                seen[Key()] = rows.Count;
                var result = circuit.Press(branch, gate); rows.Add(new(last, result.Events));
                if (result.Events.Count > 0) last = result.Events[^1].High;
            }
            int mu = seen[Key()]; cycles.Add(new(mu, rows.Count - mu, rows));
        }
        return cycles;
    }
    static BigInteger Pulses(string s, int part)
    {
        var network = new Dictionary<string, Module>();
        foreach (var line in Lines(s))
        {
            var f = line.Split(" -> "); char kind = f[0][0] is '%' or '&' ? f[0][0] : 'b';
            network.Add(kind == 'b' ? f[0] : f[0][1..], new(kind, f[1].Split(", ")));
        }
        var circuit = new Circuit(network);
        if (part == 1)
        {
            long low = 0, high = 0;
            for (int t = 0; t < 1000; t++) { var r = circuit.Press(); low += r.Low; high += r.High; }
            return (BigInteger)low * high;
        }
        var cycles = Branches(network);
        if (cycles != null)
        {
            int threshold = cycles.Max(c => c.Mu) + 1;
            for (int t = 1; t < threshold; t++) if (circuit.Press().Rx) return t;
            var keys = cycles.SelectMany(c => c.Rows.Skip(c.Mu).SelectMany(r => r.Events.Where(e => e.High).Select(e => e.Path))).DistinctBy(p => string.Join(',', p)).ToArray();
            BigInteger? answer = null;
            foreach (var key in keys)
            {
                var allowed = new List<(int Period, HashSet<int> Residues, HashSet<int> Triggers)>();
                foreach (var c in cycles)
                {
                    var residues = new HashSet<int>(); var triggers = new HashSet<int>();
                    for (int i = c.Mu; i < c.Mu + c.Period; i++)
                    {
                        bool last = c.Rows[i].Last;
                        foreach (var e in c.Rows[i].Events)
                        {
                            int comparison = PathCompare(e.Path, key);
                            if (comparison <= 0) last = e.High;
                            if (comparison == 0 && e.High) triggers.Add((i + 1) % c.Period);
                        }
                        if (last) residues.Add((i + 1) % c.Period);
                    }
                    allowed.Add((c.Period, residues, triggers));
                }
                for (int pivot = 0; pivot < cycles.Count; pivot++)
                {
                    var candidates = new HashSet<(BigInteger A, BigInteger M)> { (0, 1) };
                    for (int i = 0; i < allowed.Count; i++)
                    {
                        var c = allowed[i]; var next = new HashSet<(BigInteger, BigInteger)>();
                        foreach (var (a, m) in candidates) foreach (int b in c.Residues.Where(b => i != pivot || c.Triggers.Contains(b)))
                            if (Crt(a, m, b, c.Period) is { } pair) next.Add(pair);
                        candidates = next;
                    }
                    foreach (var (a, m) in candidates) { var t = AtLeast(a, m, threshold); if (answer == null || t < answer) answer = t; }
                }
            }
            return answer ?? throw new InvalidOperationException("rx never receives low");
        }
        var seen = new HashSet<string>(); long time = 0;
        while (seen.Add(circuit.Key())) { time++; if (circuit.Press().Rx) return time; }
        throw new InvalidOperationException("rx never receives low");
    }
    public static BigInteger Garden(string s, int steps, bool infinite)
    {
        var g = Grid(s);
        var starts = (from y in Enumerable.Range(0, g.Length) from x in Enumerable.Range(0, g[0].Length) where g[y][x] == 'S' select (X: x, Y: y)).ToArray();
        Require(starts.Length == 1);
        int Mod(int x, int n) => (x % n + n) % n;
        BigInteger Walk()
        {
            IEnumerable<(int X, int Y)> Neighbours((int X, int Y) p) => Dirs.Select(d => (X: p.X + d.X, Y: p.Y + d.Y)).Where(q => (infinite || q.X >= 0 && q.Y >= 0 && q.X < g[0].Length && q.Y < g.Length) && g[Mod(q.Y, g.Length)][Mod(q.X, g[0].Length)] != '#');
            if (steps > 0 && !Neighbours(starts[0]).Any()) return 0;
            var distances = new Dictionary<(int X, int Y), int> { [starts[0]] = 0 };
            var queue = new Queue<(int X, int Y)>(); queue.Enqueue(starts[0]);
            BigInteger total = 0;
            while (queue.TryDequeue(out var p))
            {
                int d = distances[p];
                if (d % 2 == steps % 2) total++;
                if (d < steps) foreach (var q in Neighbours(p)) if (distances.TryAdd(q, d + 1)) queue.Enqueue(q);
            }
            return total;
        }
        if (infinite && steps > 0 && Dirs.All(d => g[Mod(starts[0].Y + d.Y, g.Length)][Mod(starts[0].X + d.X, g[0].Length)] == '#')) return 0;
        if (g.Length != g[0].Length) return Walk();
        if (!infinite || steps <= 200)
        {
            var frontier = starts.ToHashSet();
            for (int i = 0; i < steps; i++)
            {
                var next = new HashSet<(int X, int Y)>();
                foreach (var (x, y) in frontier) foreach (var (dx, dy) in Dirs)
                {
                    int xx = x + dx, yy = y + dy;
                    if ((infinite || xx >= 0 && yy >= 0 && xx < g[0].Length && yy < g.Length) && g[Mod(yy, g.Length)][Mod(xx, g[0].Length)] != '#') next.Add((xx, yy));
                }
                frontier = next;
            }
            return frontier.Count;
        }
        int n = g.Length; Require(n == g[0].Length, "Large garden needs square tile");
        for (int k = 1; k <= 4; k++)
        {
            var distances = new Dictionary<(int X, int Y), int> { [starts[0]] = 0 }; var queue = new Queue<(int X, int Y)>(); queue.Enqueue(starts[0]);
            while (queue.TryDequeue(out var p)) foreach (var (dx, dy) in Dirs)
            {
                var q = (X: p.X + dx, Y: p.Y + dy);
                if (q.X < -(k + 2) * n || q.Y < -(k + 2) * n || q.X >= (k + 3) * n || q.Y >= (k + 3) * n || g[Mod(q.Y, n)][Mod(q.X, n)] == '#' || distances.ContainsKey(q)) continue;
                distances[q] = distances[p] + 1; queue.Enqueue(q);
            }
            int? Label(int x, int y)
            {
                int xx = Mod(x, n), yy = Mod(y, n), tx = (x - xx) / n, ty = (y - yy) / n, cx = Math.Clamp(tx, -k, k), cy = Math.Clamp(ty, -k, k);
                return distances.TryGetValue((cx * n + xx, cy * n + yy), out int d) ? d + n * (Math.Abs(tx - cx) + Math.Abs(ty - cy)) : null;
            }
            bool valid = true;
            for (int ty = -k - 1; ty <= k + 1; ty++) for (int tx = -k - 1; tx <= k + 1; tx++)
                for (int yy = 0; yy < n; yy++) for (int xx = 0; xx < n; xx++)
                {
                    if (g[yy][xx] == '#') continue;
                    int x = tx * n + xx, y = ty * n + yy; int? d = Label(x, y);
                    var neighbours = Dirs.Where(v => g[Mod(y + v.Y, n)][Mod(x + v.X, n)] != '#').Select(v => Label(x + v.X, y + v.Y)).ToArray();
                    if (d == null) valid &= neighbours.All(v => v == null);
                    else valid &= neighbours.All(v => v != null && Math.Abs(v.Value - d.Value) <= 1) && ((x, y) == starts[0] && d == 0 || d > 0 && neighbours.Contains(d - 1));
                }
            if (!valid) continue;
            BigInteger total = 0;
            for (int ty = -k; ty <= k; ty++) for (int tx = -k; tx <= k; tx++)
                for (int y = 0; y < n; y++) for (int x = 0; x < n; x++)
                {
                    if (!distances.TryGetValue((tx * n + x, ty * n + y), out int d) || d > steps) continue;
                    int dimensions = (Math.Abs(tx) == k ? 1 : 0) + (Math.Abs(ty) == k ? 1 : 0);
                    if (dimensions == 0) { if ((steps - d) % 2 == 0) total++; continue; }
                    long limit = (steps - d) / n, first = (steps - d) % 2, stride = 2, count = Math.Max(0, (limit - first + 2) / 2);
                    if (n % 2 == 0) { if ((steps - d) % 2 != 0) continue; first = 0; stride = 1; count = limit + 1; }
                    total += dimensions == 1 ? count : (BigInteger)count * (first + 1) + (BigInteger)stride * count * (count - 1) / 2;
                }
            return total;
        }
        return Walk();
    }
    static long Bricks(string s, int part)
    {
        var bricks = Lines(s).Select(Nums).OrderBy(v => v[2]).ToArray();
        var top = new Dictionary<(long, long), (long Height, int Brick)>();
        var parents = new List<HashSet<int>>(); var children = Enumerable.Range(0, bricks.Length).Select(_ => new HashSet<int>()).ToArray();
        for (int i = 0; i < bricks.Length; i++)
        {
            var b = bricks[i]; Require(b.Length == 6 && b[0] <= b[3] && b[1] <= b[4] && b[2] >= 1 && b[2] <= b[5]);
            var cells = new List<(long, long)>();
            for (long x = b[0]; x <= b[3]; x++) for (long y = b[1]; y <= b[4]; y++) cells.Add((x, y));
            long height = cells.Select(c => top.GetValueOrDefault(c).Height).Max();
            var support = cells.Where(c => top.ContainsKey(c) && top[c].Height == height).Select(c => top[c].Brick).ToHashSet(); parents.Add(support);
            foreach (int p in support) children[p].Add(i);
            foreach (var cell in cells) top[cell] = (height + b[5] - b[2] + 1, i);
        }
        if (part == 1) return Enumerable.Range(0, bricks.Length).Count(i => children[i].All(c => parents[c].Count > 1));
        long total = 0;
        for (int i = 0; i < bricks.Length; i++)
        {
            var fallen = new HashSet<int> { i }; var pending = new Queue<int>(children[i]);
            while (pending.TryDequeue(out int b)) if (!fallen.Contains(b) && parents[b].IsSubsetOf(fallen)) { fallen.Add(b); foreach (int c in children[b]) pending.Enqueue(c); }
            total += fallen.Count - 1;
        }
        return total;
    }
    static long Hike(string s, int part)
    {
        var g = Grid(s); var start = (X: g[0].IndexOf('.'), Y: 0); var end = (X: g[^1].IndexOf('.'), Y: g.Length - 1);
        var cells = (from y in Enumerable.Range(0, g.Length) from x in Enumerable.Range(0, g[0].Length) where g[y][x] != '#' select (X: x, Y: y)).ToHashSet();
        (int X, int Y)[] Neighbours((int X, int Y) p, bool slopes)
        {
            int forced = ">v<^".IndexOf(g[p.Y][p.X]);
            return (slopes && forced >= 0 ? new[] { forced } : Enumerable.Range(0, 4)).Select(d => (X: p.X + Dirs[d].X, Y: p.Y + Dirs[d].Y)).Where(cells.Contains).ToArray();
        }
        var nodes = cells.Where(p => Neighbours(p, false).Length != 2 || p == start || p == end).ToHashSet();
        var graph = nodes.ToDictionary(p => p, _ => new List<((int X, int Y) P, int Distance)>());
        foreach (var node in nodes) foreach (var next in Neighbours(node, part == 1))
        {
            var previous = node; var current = next; int distance = 1; var seen = new HashSet<(int, int)> { node };
            while (!nodes.Contains(current))
            {
                if (!seen.Add(current)) break;
                var exits = Neighbours(current, part == 1).Where(p => p != previous).ToArray();
                if (exits.Length != 1) break;
                previous = current; current = exits[0]; distance++;
            }
            if (nodes.Contains(current) && current != node) graph[node].Add((current, distance));
        }
        var visited = new HashSet<(int, int)> { start };
        int Longest((int, int) node)
        {
            if (node == end) return 0;
            int best = -1;
            foreach (var (next, d) in graph[node]) if (visited.Add(next)) { int tail = Longest(next); if (tail >= 0) best = Math.Max(best, d + tail); visited.Remove(next); }
            return best;
        }
        int answer = Longest(start); Require(answer >= 0); return answer;
    }
    readonly record struct Rat
    {
        public readonly BigInteger N, D;
        public Rat(BigInteger n, BigInteger d) { Require(d != 0); if (d < 0) { n = -n; d = -d; } var g = BigInteger.GreatestCommonDivisor(n, d); N = n / g; D = d / g; }
        public static implicit operator Rat(BigInteger n) => new(n, 1);
        public static Rat operator +(Rat a, Rat b) => new(a.N * b.D + b.N * a.D, a.D * b.D);
        public static Rat operator -(Rat a, Rat b) => new(a.N * b.D - b.N * a.D, a.D * b.D);
        public static Rat operator *(Rat a, Rat b) => new(a.N * b.N, a.D * b.D);
        public static Rat operator /(Rat a, Rat b) => new(a.N * b.D, a.D * b.N);
    }
    static BigInteger[][] Hail(string s) => Lines(s).Select(l => Nums(l).Select(v => new BigInteger(v)).ToArray()).ToArray();
    public static BigInteger Intersections(string s, long lo, long hi)
    {
        var stones = Hail(s); BigInteger total = 0;
        for (int i = 0; i < stones.Length; i++) for (int j = i + 1; j < stones.Length; j++)
        {
            var p = stones[i]; var q = stones[j]; Require(p.Length == 6 && q.Length == 6);
            BigInteger det = p[3] * q[4] - p[4] * q[3];
            if (det == 0) continue;
            BigInteger dx = q[0] - p[0], dy = q[1] - p[1], t = dx * q[4] - dy * q[3], u = dx * p[4] - dy * p[3];
            if (det < 0) { det = -det; t = -t; u = -u; }
            if (t >= 0 && u >= 0 && Enumerable.Range(0, 2).All(k => lo * det <= p[k] * det + t * p[k + 3] && p[k] * det + t * p[k + 3] <= hi * det)) total++;
        }
        return total;
    }
    static BigInteger[] Cross(BigInteger[] a, BigInteger[] b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
    static BigInteger Rock(string s)
    {
        var stones = Hail(s); var basis = new SortedDictionary<int, Rat[]>(); var p = stones[0][..3]; var v = stones[0][3..];
        foreach (var stone in stones.Skip(1))
        {
            var q = stone[..3]; var w = stone[3..]; var dv = v.Zip(w, (a, b) => a - b).ToArray(); var dp = p.Zip(q, (a, b) => a - b).ToArray();
            var rhs = Cross(p, v).Zip(Cross(q, w), (a, b) => a - b).ToArray();
            var units = Enumerable.Range(0, 3).Select(j => Enumerable.Range(0, 3).Select(i => new BigInteger(i == j ? 1 : 0)).ToArray()).ToArray();
            var cols = units.Select(e => Cross(e, dv)).Concat(units.Select(e => Cross(dp, e))).ToArray();
            for (int c = 0; c < 3; c++)
            {
                var row = cols.Select(col => new Rat(col[c], 1)).Append(new Rat(rhs[c], 1)).ToArray();
                foreach (var (pivot, known) in basis) { var factor = row[pivot]; for (int j = 0; j < 7; j++) row[j] -= factor * known[j]; }
                int k = Array.FindIndex(row, 0, 6, x => x.N != 0);
                if (k < 0) { Require(row[6].N == 0, "Inconsistent hailstones"); continue; }
                var divisor = row[k]; for (int j = 0; j < 7; j++) row[j] /= divisor;
                basis.Add(k, row);
            }
        }
        Require(basis.Count == 6, "Rock not uniquely determined");
        var answer = Enumerable.Repeat(new Rat(0, 1), 6).ToArray();
        for (int i = 5; i >= 0; i--) { answer[i] = basis[i][6]; for (int j = i + 1; j < 6; j++) answer[i] -= basis[i][j] * answer[j]; }
        foreach (var stone in stones)
        {
            Rat t = new(0, 1); bool found = false;
            for (int i = 0; i < 3; i++) if (answer[i + 3] != new Rat(stone[i + 3], 1)) { t = (answer[i] - (Rat)stone[i]) / ((Rat)stone[i + 3] - answer[i + 3]); found = true; break; }
            Require(!found || t.N >= 0);
            for (int i = 0; i < 3; i++) Require(answer[i] + t * answer[i + 3] == (Rat)stone[i] + t * (Rat)stone[i + 3], "Rock misses hailstone");
        }
        var sum = answer[0] + answer[1] + answer[2]; Require(sum.D == 1); return sum.N;
    }
    static long Cut(string s)
    {
        var edges = new HashSet<(string, string)>();
        foreach (var line in Lines(s)) { var f = line.Split(':'); foreach (var b in f[1].Split(' ', StringSplitOptions.RemoveEmptyEntries)) if (b != f[0]) edges.Add(string.CompareOrdinal(f[0], b) < 0 ? (f[0], b) : (b, f[0])); }
        var names = edges.SelectMany(e => new[] { e.Item1, e.Item2 }).Distinct().Order().ToArray(); int n = names.Length; Require(n > 1);
        var weights = new long[n, n]; foreach (var (a, b) in edges) { int i = Array.IndexOf(names, a), j = Array.IndexOf(names, b); weights[i, j]++; weights[j, i]++; }
        var vertices = Enumerable.Range(0, n).ToList(); var sizes = Enumerable.Repeat(1, n).ToArray(); long best = long.MaxValue, answer = 0;
        while (vertices.Count > 1)
        {
            var used = new HashSet<int>(); var connection = new long[n]; int previous = -1;
            for (int phase = 0; phase < vertices.Count; phase++)
            {
                int selected = vertices.Where(v => !used.Contains(v)).MaxBy(v => connection[v]); used.Add(selected);
                if (phase == vertices.Count - 1)
                {
                    if (connection[selected] < best) { best = connection[selected]; answer = (long)sizes[selected] * (n - sizes[selected]); }
                    foreach (int vtx in vertices.Where(vtx => vtx != previous && vtx != selected)) weights[previous, vtx] = weights[vtx, previous] = weights[previous, vtx] + weights[selected, vtx];
                    sizes[previous] += sizes[selected]; vertices.Remove(selected); break;
                }
                previous = selected; foreach (int vtx in vertices.Where(vtx => !used.Contains(vtx))) connection[vtx] += weights[selected, vtx];
            }
        }
        return answer;
    }
}
