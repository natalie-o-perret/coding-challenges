using System.Numerics;
using System.Text.RegularExpressions;

namespace Advent2021;

public static partial class Puzzles
{
    public static string Day17(string input, int part)
    {
        var m = Regex.Match(input.Trim(), @"^target area: x=(-?\d+)\.\.(-?\d+), y=(-?\d+)\.\.(-?\d+)$");
        Require(m.Success);
        var bounds = m.Groups.Cast<Group>().Skip(1).Select(g => (long)int.Parse(g.Value)).ToArray();
        long xlo = bounds[0], xhi = bounds[1], ylo = bounds[2], yhi = bounds[3];
        Require(xlo <= xhi && ylo <= yhi);
        var times = new Dictionary<long, HashSet<long>>();
        var tails = new List<(long Time, long Vx)>();
        long last = 0;
        for (long initial = Math.Min(xlo, 0); initial <= Math.Max(xhi, 0); initial++)
        {
            long x = 0, vx = initial, time = 0;
            do
            {
                time++;
                x += vx;
                vx -= Math.Sign(vx);
                if (x >= xlo && x <= xhi)
                {
                    if (!times.TryGetValue(time, out var set)) times[time] = set = new();
                    set.Add(initial);
                    last = Math.Max(last, time);
                    if (vx == 0) tails.Add((time, initial));
                }
            } while (vx != 0 && !(vx > 0 && x > xhi) && !(vx < 0 && x < xlo));
        }
        Require(!(tails.Count > 0 && ylo <= 0 && yhi >= 0), "Infinitely many hitting velocities and unbounded height");
        long maxTime = tails.Count == 0 ? last : 2 * Math.Max(Math.Abs(ylo), Math.Abs(yhi));
        var hits = new HashSet<(long, long)>();
        var persistent = new HashSet<long>();
        var sortedTails = tails.OrderBy(t => t.Time).ToArray();
        int tailIndex = 0;
        BigInteger best = 0;
        BigInteger Floor(BigInteger a, BigInteger b) { var q = BigInteger.DivRem(a, b, out var r); return r < 0 ? q - 1 : q; }
        for (long t = 1; t <= maxTime; t++)
        {
            while (tailIndex < sortedTails.Length && sortedTails[tailIndex].Time <= t) persistent.Add(sortedTails[tailIndex++].Vx);
            var velocities = new HashSet<long>(persistent);
            if (times.TryGetValue(t, out var transient)) velocities.UnionWith(transient);
            if (velocities.Count == 0) continue;
            BigInteger fall = (BigInteger)t * (t - 1) / 2;
            long low = (long)-Floor(-((BigInteger)ylo + fall), t), high = (long)Floor((BigInteger)yhi + fall, t);
            foreach (long vx in velocities)
                for (long vy = low; vy <= high; vy++)
                    if (hits.Add((vx, vy)) && vy > 0) best = BigInteger.Max(best, (BigInteger)vy * (vy + 1) / 2);
        }
        Require(hits.Count > 0, "No hitting velocity");
        return (part == 1 ? best : hits.Count).ToString();
    }

    readonly record struct Snail(BigInteger Value, int Depth);

    static List<Snail> ParseSnail(string text)
    {
        int pos = 0;
        var result = new List<Snail>();
        void Parse(int depth)
        {
            Require(pos < text.Length);
            if (text[pos] == '[')
            {
                pos++;
                Parse(depth + 1);
                Require(pos < text.Length && text[pos++] == ',');
                Parse(depth + 1);
                Require(pos < text.Length && text[pos++] == ']');
            }
            else
            {
                int start = pos;
                while (pos < text.Length && char.IsAsciiDigit(text[pos])) pos++;
                Require(pos > start);
                result.Add(new(BigInteger.Parse(text[start..pos]), depth));
            }
        }
        Require(text.StartsWith('['));
        Parse(0);
        Require(pos == text.Length);
        return result;
    }

    static List<Snail> AddSnail(List<Snail> a, List<Snail> b)
    {
        var values = a.Concat(b).Select(s => s with { Depth = s.Depth + 1 }).ToList();
        while (true)
        {
            bool changed = false;
            for (int i = 0; i + 1 < values.Count; i++)
            {
                var left = values[i];
                var right = values[i + 1];
                if (left.Depth <= 4 || left.Depth != right.Depth) continue;
                if (i > 0) values[i - 1] = values[i - 1] with { Value = values[i - 1].Value + left.Value };
                if (i + 2 < values.Count) values[i + 2] = values[i + 2] with { Value = values[i + 2].Value + right.Value };
                values[i] = new(0, left.Depth - 1);
                values.RemoveAt(i + 1);
                changed = true;
                break;
            }
            if (changed) continue;
            for (int i = 0; i < values.Count; i++)
            {
                var s = values[i];
                if (s.Value < 10) continue;
                values[i] = new(s.Value / 2, s.Depth + 1);
                values.Insert(i + 1, new((s.Value + 1) / 2, s.Depth + 1));
                changed = true;
                break;
            }
            if (!changed) return values;
        }
    }

    static BigInteger Magnitude(List<Snail> snail)
    {
        var stack = new List<Snail>();
        foreach (var s in snail)
        {
            stack.Add(s);
            while (stack.Count > 1 && stack[^1].Depth == stack[^2].Depth)
            {
                var right = stack[^1];
                var left = stack[^2];
                stack.RemoveRange(stack.Count - 2, 2);
                stack.Add(new(left.Value * 3 + right.Value * 2, left.Depth - 1));
            }
        }
        Require(stack.Count == 1 && stack[0].Depth == 0);
        return stack[0].Value;
    }

    public static string Day18(string input, int part)
    {
        var numbers = Lines(input).Select(ParseSnail).ToArray();
        Require(numbers.Length >= (part == 1 ? 1 : 2));
        if (part == 1) return Magnitude(numbers.Skip(1).Aggregate(numbers[0], AddSnail)).ToString();
        BigInteger best = 0;
        for (int i = 0; i < numbers.Length; i++)
            for (int j = 0; j < numbers.Length; j++)
                if (i != j) best = BigInteger.Max(best, Magnitude(AddSnail(numbers[i], numbers[j])));
        return best.ToString();
    }

    readonly record struct Point3(long X, long Y, long Z)
    {
        public static Point3 operator +(Point3 a, Point3 b) => new(a.X + b.X, a.Y + b.Y, a.Z + b.Z);
        public static Point3 operator -(Point3 a, Point3 b) => new(a.X - b.X, a.Y - b.Y, a.Z - b.Z);
    }

    static Point3[][] Orientations(Point3[] points)
    {
        int[][] permutations = [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]];
        var result = new List<Point3[]>();
        foreach (var p in permutations)
        {
            int inversions = 0;
            for (int i = 0; i < 3; i++) for (int j = i + 1; j < 3; j++) if (p[i] > p[j]) inversions++;
            foreach (int sx in new[] { -1, 1 }) foreach (int sy in new[] { -1, 1 }) foreach (int sz in new[] { -1, 1 })
            {
                if (sx * sy * sz != (inversions % 2 == 0 ? 1 : -1)) continue;
                result.Add(points.Select(point =>
                {
                    long[] v = [point.X, point.Y, point.Z];
                    return new Point3(v[p[0]] * sx, v[p[1]] * sy, v[p[2]] * sz);
                }).ToArray());
            }
        }
        return result.ToArray();
    }

    public static string Day19(string input, int part)
    {
        var scanners = Blocks(input).Select(block =>
        {
            var rows = Lines(block);
            Require(rows.Length > 1 && Regex.IsMatch(rows[0], @"^--- scanner \d+ ---$"));
            var points = rows.Skip(1).Select(line =>
            {
                Require(Regex.IsMatch(line, @"^-?\d+,-?\d+,-?\d+$"));
                var n = Numbers(line);
                return new Point3(n[0], n[1], n[2]);
            }).ToArray();
            Require(points.Distinct().Count() == points.Length);
            return points;
        }).ToArray();
        Require(scanners.Length > 0);
        var beacons = scanners[0].ToHashSet();
        var positions = new List<Point3> { new(0, 0, 0) };
        var unresolved = scanners.Skip(1).Select(Orientations).ToList();
        while (unresolved.Count > 0)
        {
            bool progress = false;
            for (int i = unresolved.Count - 1; i >= 0; i--)
            {
                bool found = false;
                foreach (var rotated in unresolved[i])
                {
                    var votes = new Dictionary<Point3, int>();
                    foreach (var a in beacons) foreach (var b in rotated)
                    {
                        var shift = a - b;
                        votes[shift] = votes.GetValueOrDefault(shift) + 1;
                    }
                    foreach (var (shift, count) in votes)
                    {
                        if (count < 12 || rotated.Count(b => beacons.Contains(b + shift)) < 12) continue;
                        beacons.UnionWith(rotated.Select(b => b + shift));
                        positions.Add(shift);
                        unresolved.RemoveAt(i);
                        progress = found = true;
                        break;
                    }
                    if (found) break;
                }
            }
            Require(progress, "Scanners cannot be aligned with twelve overlapping beacons");
        }
        if (part == 1) return beacons.Count.ToString();
        BigInteger best = 0;
        foreach (var a in positions) foreach (var b in positions)
            best = BigInteger.Max(best, BigInteger.Abs((BigInteger)a.X - b.X) + BigInteger.Abs((BigInteger)a.Y - b.Y) + BigInteger.Abs((BigInteger)a.Z - b.Z));
        return best.ToString();
    }

    public static BigInteger Enhance(string input, int steps)
    {
        var blocks = Blocks(input);
        Require(blocks.Length == 2);
        string algorithm = blocks[0];
        var image = Lines(blocks[1]);
        Require(algorithm.Length == 512 && algorithm.All(c => c is '#' or '.'));
        Require(image.Length > 0 && image[0].Length > 0 && image.All(r => r.Length == image[0].Length && r.All(c => c is '#' or '.')));
        var exceptions = new HashSet<(int X, int Y)>();
        for (int y = 0; y < image.Length; y++) for (int x = 0; x < image[0].Length; x++) if (image[y][x] == '#') exceptions.Add((x, y));
        bool background = false;
        for (int step = 0; step < steps; step++)
        {
            bool nextBackground = algorithm[background ? 511 : 0] == '#';
            var next = new HashSet<(int X, int Y)>();
            if (exceptions.Count > 0)
            {
                int xmin = exceptions.Min(p => p.X) - 1, xmax = exceptions.Max(p => p.X) + 1;
                int ymin = exceptions.Min(p => p.Y) - 1, ymax = exceptions.Max(p => p.Y) + 1;
                for (int y = ymin; y <= ymax; y++) for (int x = xmin; x <= xmax; x++)
                {
                    int index = 0;
                    for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++) index = index * 2 + ((background ^ exceptions.Contains((x + dx, y + dy))) ? 1 : 0);
                    if ((algorithm[index] == '#') != nextBackground) next.Add((x, y));
                }
            }
            exceptions = next;
            background = nextBackground;
        }
        Require(!background, "The final image has infinitely many lit pixels");
        return exceptions.Count;
    }

    public static string Day20(string input, int part) => Enhance(input, part == 1 ? 2 : 50).ToString();

    public static string Day21(string input, int part)
    {
        var rows = Lines(input);
        Require(rows.Length == 2);
        var positions = rows.Select((line, i) =>
        {
            var match = Regex.Match(line, $@"^Player {i + 1} starting position: (\d+)$");
            Require(match.Success);
            int p = int.Parse(match.Groups[1].Value);
            Require(p is >= 1 and <= 10);
            return p;
        }).ToArray();
        if (part == 1)
        {
            int[] scores = [0, 0];
            int die = 0, rolls = 0, player = 0;
            while (scores.All(s => s < 1000))
            {
                int move = 0;
                for (int i = 0; i < 3; i++) { die = die % 100 + 1; move += die; rolls++; }
                positions[player] = (positions[player] + move - 1) % 10 + 1;
                scores[player] += positions[player];
                player = 1 - player;
            }
            return ((long)scores.Min() * rolls).ToString();
        }
        var cache = new Dictionary<(int, int, int, int), (BigInteger A, BigInteger B)>();
        int[] multiplicities = [1, 3, 6, 7, 6, 3, 1];
        (BigInteger A, BigInteger B) Wins(int a, int b, int sa, int sb)
        {
            if (sb >= 21) return (0, 1);
            var key = (a, b, sa, sb);
            if (cache.TryGetValue(key, out var result)) return result;
            result = (0, 0);
            for (int roll = 3; roll <= 9; roll++)
            {
                int next = (a + roll - 1) % 10 + 1;
                var child = Wins(b, next, sb, sa + next);
                result.A += child.B * multiplicities[roll - 3];
                result.B += child.A * multiplicities[roll - 3];
            }
            return cache[key] = result;
        }
        var wins = Wins(positions[0], positions[1], 0, 0);
        return BigInteger.Max(wins.A, wins.B).ToString();
    }

    readonly record struct Cuboid(long X0, long X1, long Y0, long Y1, long Z0, long Z1)
    {
        public Cuboid? Intersect(Cuboid b)
        {
            var c = new Cuboid(Math.Max(X0, b.X0), Math.Min(X1, b.X1), Math.Max(Y0, b.Y0), Math.Min(Y1, b.Y1), Math.Max(Z0, b.Z0), Math.Min(Z1, b.Z1));
            return c.X0 <= c.X1 && c.Y0 <= c.Y1 && c.Z0 <= c.Z1 ? c : null;
        }
        public BigInteger Volume => ((BigInteger)X1 - X0 + 1) * ((BigInteger)Y1 - Y0 + 1) * ((BigInteger)Z1 - Z0 + 1);
    }

    public static string Day22(string input, int part)
    {
        var terms = new Dictionary<Cuboid, BigInteger>();
        foreach (var line in Lines(input))
        {
            var match = Regex.Match(line, @"^(on|off) x=(-?\d+)\.\.(-?\d+),y=(-?\d+)\.\.(-?\d+),z=(-?\d+)\.\.(-?\d+)$");
            Require(match.Success);
            var n = match.Groups.Cast<Group>().Skip(2).Select(g => long.Parse(g.Value)).ToArray();
            var cube = new Cuboid(n[0], n[1], n[2], n[3], n[4], n[5]);
            Require(cube.X0 <= cube.X1 && cube.Y0 <= cube.Y1 && cube.Z0 <= cube.Z1);
            Cuboid? clipped = part == 1 ? cube.Intersect(new(-50, 50, -50, 50, -50, 50)) : cube;
            if (clipped is not Cuboid current) continue;
            var changes = new Dictionary<Cuboid, BigInteger>();
            foreach (var (other, sign) in terms)
                if (other.Intersect(current) is Cuboid overlap) changes[overlap] = changes.GetValueOrDefault(overlap) - sign;
            if (match.Groups[1].Value == "on") changes[current] = changes.GetValueOrDefault(current) + 1;
            foreach (var (region, change) in changes)
            {
                terms[region] = terms.GetValueOrDefault(region) + change;
                if (terms[region] == 0) terms.Remove(region);
            }
        }
        return terms.Aggregate(BigInteger.Zero, (sum, term) => sum + term.Key.Volume * term.Value).ToString();
    }
}
