using System.Numerics;
using System.Text.RegularExpressions;

namespace Advent2021;

public static partial class Puzzles
{
    static string[] Lines(string input) => input.Replace("\r", "").Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
    static string[] Blocks(string input) => Regex.Split(input.Trim().Replace("\r", ""), @"\n\s*\n");
    static void Require(bool condition, string message = "Invalid input")
    {
        if (!condition) throw new ArgumentException(message);
    }
    static long[] Numbers(string text) => Regex.Matches(text, @"-?\d+").Select(m => long.Parse(m.Value)).ToArray();
    public static bool Rejects(Func<string> action)
    {
        try { action(); return false; }
        catch (ArgumentException) { return true; }
    }
    static int[][] Grid(string input, int minimum = 0)
    {
        var rows = Lines(input);
        Require(rows.Length > 0 && rows[0].Length > 0 && rows.All(r => r.Length == rows[0].Length));
        Require(rows.All(r => r.All(c => c >= '0' + minimum && c <= '9')));
        return rows.Select(r => r.Select(c => c - '0').ToArray()).ToArray();
    }

    public static string Day01(string input, int part)
    {
        var values = Lines(input).Select(long.Parse).ToArray();
        int gap = part == 1 ? 1 : 3;
        return Enumerable.Range(gap, Math.Max(0, values.Length - gap)).Count(i => values[i] > values[i - gap]).ToString();
    }

    public static string Day02(string input, int part)
    {
        long x = 0, depth = 0, aim = 0;
        foreach (var line in Lines(input))
        {
            var words = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
            Require(words.Length == 2);
            long n = long.Parse(words[1]);
            Require(n >= 0);
            switch (words[0])
            {
                case "forward": x += n; if (part == 2) depth += aim * n; break;
                case "down": if (part == 1) depth += n; else aim += n; break;
                case "up": if (part == 1) depth -= n; else aim -= n; break;
                default: throw new ArgumentException("Unknown command");
            }
        }
        return ((BigInteger)x * depth).ToString();
    }

    static BigInteger Binary(string bits) => bits.Aggregate(BigInteger.Zero, (n, c) => n * 2 + (c - '0'));

    public static string Day03(string input, int part)
    {
        var rows = Lines(input);
        Require(rows.Length > 0 && rows[0].Length > 0 && rows.All(r => r.Length == rows[0].Length && r.All(c => c is '0' or '1')));
        int width = rows[0].Length;
        if (part == 1)
        {
            string gamma = new(Enumerable.Range(0, width).Select(i => rows.Count(r => r[i] == '1') * 2 >= rows.Length ? '1' : '0').ToArray());
            return (Binary(gamma) * (BigInteger.Pow(2, width) - 1 - Binary(gamma))).ToString();
        }
        BigInteger Rating(bool oxygen)
        {
            var candidates = rows.ToList();
            for (int i = 0; i < width && candidates.Count > 1; i++)
            {
                int ones = candidates.Count(r => r[i] == '1'), zeros = candidates.Count - ones;
                char bit = ones == 0 ? '0' : zeros == 0 ? '1' : (oxygen ? ones >= zeros : ones < zeros) ? '1' : '0';
                candidates = candidates.Where(r => r[i] == bit).ToList();
            }
            Require(candidates.Count > 0 && candidates.Distinct().Count() == 1);
            return Binary(candidates[0]);
        }
        return (Rating(true) * Rating(false)).ToString();
    }

    public static string Day04(string input, int part)
    {
        var blocks = Blocks(input);
        Require(blocks.Length >= 2);
        var draws = blocks[0].Split(',').Select(long.Parse).ToArray();
        var boards = blocks.Skip(1).Select(b => Lines(b).Select(r => r.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Select(long.Parse).ToArray()).ToArray()).ToArray();
        Require(boards.All(b => b.Length == 5 && b.All(r => r.Length == 5)));
        var marked = new HashSet<long>();
        var won = new HashSet<int>();
        BigInteger? last = null;
        foreach (long draw in draws)
        {
            marked.Add(draw);
            for (int i = 0; i < boards.Length; i++)
            {
                var b = boards[i];
                if (won.Contains(i) || !(b.Any(r => r.All(marked.Contains)) || Enumerable.Range(0, 5).Any(x => b.All(r => marked.Contains(r[x]))))) continue;
                won.Add(i);
                last = b.SelectMany(r => r).Where(n => !marked.Contains(n)).Aggregate(BigInteger.Zero, (s, n) => s + n) * draw;
                if (part == 1 || won.Count == boards.Length) return last.Value.ToString();
            }
        }
        throw new ArgumentException("Not every required board wins");
    }

    public static string Day05(string input, int part)
    {
        var counts = new Dictionary<(long, long), int>();
        foreach (var line in Lines(input))
        {
            var m = Regex.Match(line, @"^(-?\d+),(-?\d+)\s*->\s*(-?\d+),(-?\d+)$");
            Require(m.Success);
            var n = m.Groups.Cast<Group>().Skip(1).Select(g => long.Parse(g.Value)).ToArray();
            long dx = n[2] - n[0], dy = n[3] - n[1];
            if (dx != 0 && dy != 0)
            {
                if (part == 1) continue;
                Require(Math.Abs(dx) == Math.Abs(dy), "Only horizontal, vertical and 45 degree vents are supported");
            }
            long steps = Math.Max(Math.Abs(dx), Math.Abs(dy));
            for (long i = 0; i <= steps; i++)
            {
                var p = (n[0] + i * Math.Sign(dx), n[1] + i * Math.Sign(dy));
                counts[p] = counts.GetValueOrDefault(p) + 1;
            }
        }
        return counts.Values.Count(n => n >= 2).ToString();
    }

    public static BigInteger Fish(string input, int days)
    {
        var counts = new BigInteger[9];
        foreach (var token in input.Trim().Split(','))
        {
            int n = int.Parse(token);
            Require(n is >= 0 and <= 8);
            counts[n]++;
        }
        for (int day = 0; day < days; day++)
        {
            BigInteger born = counts[0];
            Array.Copy(counts, 1, counts, 0, 8);
            counts[8] = born;
            counts[6] += born;
        }
        return counts.Aggregate(BigInteger.Zero, (a, b) => a + b);
    }

    public static string Day06(string input, int part) => Fish(input, part == 1 ? 80 : 256).ToString();

    public static string Day07(string input, int part)
    {
        var positions = input.Trim().Split(',').Select(long.Parse).Order().ToArray();
        Require(positions.Length > 0);
        BigInteger Cost(BigInteger target) => positions.Aggregate(BigInteger.Zero, (sum, p) =>
        {
            var d = BigInteger.Abs(p - target);
            return sum + (part == 1 ? d : d * (d + 1) / 2);
        });
        if (part == 1) return Cost(positions[positions.Length / 2]).ToString();
        var mean = positions.Aggregate(BigInteger.Zero, (s, p) => s + p) / positions.Length;
        return new[] { Cost(mean - 1), Cost(mean), Cost(mean + 1) }.Min().ToString();
    }

    public static string Day08(string input, int part)
    {
        int Mask(string text)
        {
            Require(text.Length > 0 && text.All(c => c is >= 'a' and <= 'g') && text.Distinct().Count() == text.Length);
            return text.Aggregate(0, (m, c) => m | 1 << (c - 'a'));
        }
        long answer = 0;
        foreach (var line in Lines(input))
        {
            var halves = line.Split('|');
            Require(halves.Length == 2);
            var signals = halves[0].Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(Mask).ToArray();
            var output = halves[1].Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(Mask).ToArray();
            Require(signals.Length == 10 && signals.Distinct().Count() == 10 && output.Length == 4);
            if (part == 1)
            {
                answer += output.Count(m => BitOperations.PopCount((uint)m) is 2 or 3 or 4 or 7);
                continue;
            }
            var digits = new int[10];
            int Unique(Func<int, bool> predicate)
            {
                var found = signals.Where(predicate).ToArray();
                Require(found.Length == 1, "Invalid display patterns");
                return found[0];
            }
            int Size(int m) => BitOperations.PopCount((uint)m);
            digits[1] = Unique(m => Size(m) == 2);
            digits[4] = Unique(m => Size(m) == 4);
            digits[7] = Unique(m => Size(m) == 3);
            digits[8] = Unique(m => Size(m) == 7);
            digits[9] = Unique(m => Size(m) == 6 && (m & digits[4]) == digits[4]);
            digits[0] = Unique(m => Size(m) == 6 && m != digits[9] && (m & digits[1]) == digits[1]);
            digits[6] = Unique(m => Size(m) == 6 && m != digits[9] && m != digits[0]);
            digits[3] = Unique(m => Size(m) == 5 && (m & digits[1]) == digits[1]);
            digits[5] = Unique(m => Size(m) == 5 && (m & digits[6]) == m);
            digits[2] = Unique(m => Size(m) == 5 && m != digits[3] && m != digits[5]);
            int value = 0;
            foreach (int mask in output)
            {
                int digit = Array.IndexOf(digits, mask);
                Require(digit >= 0);
                value = value * 10 + digit;
            }
            answer += value;
        }
        return answer.ToString();
    }
}
