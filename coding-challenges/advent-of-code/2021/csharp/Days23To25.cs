using System.Numerics;
using System.Text.RegularExpressions;

namespace Advent2021;

public static partial class Puzzles
{
    public static string Day23(string input, int part)
    {
        var rows = Lines(input);
        Require(rows.Length >= 5 && rows[0] == "#############" && Regex.IsMatch(rows[1], @"^#[.ABCD]{11}#$") && rows[^1] == "#########");
        var roomRows = rows.Skip(2).Take(rows.Length - 3).Select((r, i) =>
        {
            Require(Regex.IsMatch(r, i == 0 ? @"^###[.ABCD]#[.ABCD]#[.ABCD]#[.ABCD]###$" : @"^#[.ABCD]#[.ABCD]#[.ABCD]#[.ABCD]#$"));
            return r.Where(c => c is '.' or 'A' or 'B' or 'C' or 'D').ToArray();
        }).ToList();
        Require(roomRows.Count is 2 or 4);
        if (part == 2 && roomRows.Count == 2)
        {
            roomRows.Insert(1, "DCBA".ToCharArray());
            roomRows.Insert(2, "DBAC".ToCharArray());
        }
        int depth = roomRows.Count;
        string start = rows[1][1..^1] + string.Concat(Enumerable.Range(0, 4).SelectMany(r => roomRows.Select(row => row[r])));
        int[] doors = [2, 4, 6, 8], stops = [0, 1, 3, 5, 7, 9, 10];
        long[] energy = [1, 10, 100, 1000];
        Require(doors.All(d => start[d] == '.') && Enumerable.Range(0, 4).All(r => start.Count(c => c == 'A' + r) == depth));
        int At(int room, int d) => 11 + room * depth + d;
        for (int r = 0; r < 4; r++)
        {
            bool occupied = false;
            for (int d = 0; d < depth; d++)
            {
                if (start[At(r, d)] != '.') occupied = true;
                else Require(!occupied, "Room contains an inaccessible hole");
            }
        }
        string goal = new string('.', 11) + string.Concat(Enumerable.Range(0, 4).Select(r => new string((char)('A' + r), depth)));
        bool Clear(string state, int from, int to)
        {
            int direction = Math.Sign(to - from);
            if (direction == 0) return true;
            for (int x = from + direction; ; x += direction)
            {
                if (state[x] != '.') return false;
                if (x == to) return true;
            }
        }
        int Home(string state, int room)
        {
            int result = -1;
            for (int d = 0; d < depth; d++)
            {
                char c = state[At(room, d)];
                if (c == '.') result = d;
                else if (c != 'A' + room) return -1;
            }
            return result;
        }
        var distances = new Dictionary<string, long> { [start] = 0 };
        var queue = new PriorityQueue<string, long>();
        queue.Enqueue(start, 0);
        while (queue.TryDequeue(out var state, out long cost))
        {
            if (cost != distances[state]) continue;
            if (state == goal) return cost.ToString();
            void Move(int from, int to, long steps)
            {
                var chars = state.ToCharArray();
                char c = chars[from];
                chars[from] = '.';
                chars[to] = c;
                string next = new(chars);
                long total = cost + steps * energy[c - 'A'];
                if (total >= distances.GetValueOrDefault(next, long.MaxValue)) return;
                distances[next] = total;
                queue.Enqueue(next, total);
            }
            foreach (int x in stops)
            {
                if (state[x] == '.') continue;
                int room = state[x] - 'A', d = Home(state, room);
                if (d >= 0 && Clear(state, x, doors[room])) Move(x, At(room, d), Math.Abs(x - doors[room]) + d + 1);
            }
            for (int room = 0; room < 4; room++)
            {
                int d = 0;
                while (d < depth && state[At(room, d)] == '.') d++;
                if (d == depth) continue;
                int from = At(room, d), home = state[from] - 'A';
                if (home == room && Enumerable.Range(d, depth - d).All(i => state[At(room, i)] == state[from])) continue;
                int target = Home(state, home);
                if (home != room && target >= 0 && Clear(state, doors[room], doors[home])) Move(from, At(home, target), d + target + 2 + Math.Abs(doors[room] - doors[home]));
                foreach (int x in stops) if (Clear(state, doors[room], x)) Move(from, x, d + 1 + Math.Abs(doors[room] - x));
            }
        }
        throw new ArgumentException("Burrow has no solution");
    }

    readonly record struct Instruction(string Op, int A, int B, BigInteger Literal);
    readonly record struct Registers(BigInteger W, BigInteger X, BigInteger Y, BigInteger Z)
    {
        public BigInteger[] Array() => [W, X, Y, Z];
    }

    static Registers Execute(Instruction[] block, Registers state, int digit)
    {
        var r = state.Array();
        foreach (var instruction in block)
        {
            var (op, a, b, literal) = instruction;
            BigInteger value = b < 0 ? literal : r[b];
            r[a] = op switch
            {
                "inp" => digit,
                "add" => r[a] + value,
                "mul" => r[a] * value,
                "div" when value != 0 => r[a] / value,
                "mod" when r[a] >= 0 && value > 0 => r[a] % value,
                "eql" => r[a] == value ? 1 : 0,
                _ => throw new ArithmeticException("Invalid ALU division or modulo")
            };
        }
        return new(r[0], r[1], r[2], r[3]);
    }

    public static string Day24(string input, int part)
    {
        int Register(string s) => s.Length == 1 ? "wxyz".IndexOf(s[0]) : -1;
        var instructions = Lines(input).Select(line =>
        {
            var words = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
            Require(words.Length >= 2 && Register(words[1]) >= 0);
            string op = words[0];
            Require(op == "inp" ? words.Length == 2 : words.Length == 3 && op is "add" or "mul" or "div" or "mod" or "eql");
            int b = op == "inp" ? -1 : Register(words[2]);
            return new Instruction(op, Register(words[1]), b, op == "inp" || b >= 0 ? 0 : BigInteger.Parse(words[2]));
        }).ToArray();
        Require(instructions.Length > 0, "Empty ALU program");
        int firstInput = Array.FindIndex(instructions, instruction => instruction.Op == "inp");
        if (firstInput < 0) firstInput = instructions.Length;
        var prelude = instructions[..firstInput];
        var initial = Execute(prelude, new(0, 0, 0, 0), 0);
        var blocks = new List<Instruction[]>();
        int start = firstInput;
        for (int i = firstInput + 1; i <= instructions.Length; i++)
            if (i == instructions.Length || instructions[i].Op == "inp") { blocks.Add(instructions[start..i]); start = i; }
        string[] pattern = ["inp w", "mul x 0", "add x z", "mod x 26", "div z ?", "add x ?", "eql x w", "eql x 0", "mul y 0", "add y 25", "mul y x", "add y 1", "mul z y", "mul y 0", "add y w", "add y ?", "mul y x", "add z y"];
        bool Match(Instruction instruction, string expected)
        {
            var words = expected.Split(' ');
            if (instruction.Op != words[0] || instruction.A != Register(words[1])) return false;
            if (words.Length == 2) return true;
            if (words[2] == "?") return instruction.B < 0;
            int register = Register(words[2]);
            return register >= 0 ? instruction.B == register : instruction.B < 0 && instruction.Literal == BigInteger.Parse(words[2]);
        }
        bool canonical = initial.Z == 0 && blocks.All(block => block.Length == 18 && block.Select((instruction, i) => Match(instruction, pattern[i])).All(b => b));
        var stack = new Stack<(int Index, BigInteger Offset)>();
        var pairs = new List<(int Push, int Pop, BigInteger Offset)>();
        if (canonical)
        {
            for (int i = 0; i < blocks.Count; i++)
            {
                var block = blocks[i];
                var a = block[4].Literal;
                var b = block[5].Literal;
                var c = block[15].Literal;
                if (c < 0 || c > 16) { canonical = false; break; }
                if (a == 1 && b > 9) stack.Push((i, c));
                else if (a == 26 && b < 0 && b >= -25 && stack.Count > 0)
                {
                    var push = stack.Pop();
                    pairs.Add((push.Index, i, push.Offset + b));
                }
                else { canonical = false; break; }
            }
            canonical &= stack.Count == 0;
        }
        string result;
        if (canonical)
        {
            var digits = new char[blocks.Count];
            foreach (var (push, pop, offset) in pairs)
            {
                bool found = false;
                foreach (int digit in part == 1 ? Enumerable.Range(1, 9).Reverse() : Enumerable.Range(1, 9))
                {
                    BigInteger other = digit + offset;
                    if (other < 1 || other > 9) continue;
                    digits[push] = (char)('0' + digit);
                    digits[pop] = (char)('0' + (int)other);
                    found = true;
                    break;
                }
                Require(found, "No accepted model number");
            }
            result = new(digits);
        }
        else
        {
            var states = new Dictionary<Registers, string> { [initial] = "" };
            foreach (var block in blocks)
            {
                var next = new Dictionary<Registers, string>();
                foreach (var (state, prefix) in states) for (int digit = 1; digit <= 9; digit++)
                {
                    Registers after;
                    try { after = Execute(block, state, digit); }
                    catch (ArithmeticException) { continue; }
                    string model = prefix + digit;
                    if (!next.TryGetValue(after, out var old) || (part == 1 ? string.CompareOrdinal(model, old) > 0 : string.CompareOrdinal(model, old) < 0)) next[after] = model;
                }
                states = next;
            }
            var accepted = states.Where(p => p.Key.Z == 0).Select(p => p.Value).Order(StringComparer.Ordinal).ToArray();
            Require(accepted.Length > 0, "No accepted model number");
            result = part == 1 ? accepted[^1] : accepted[0];
        }
        var verify = Execute(prelude, new(0, 0, 0, 0), 0);
        Require(result.Length == blocks.Count && result.All(c => c is >= '1' and <= '9'));
        for (int i = 0; i < blocks.Count; i++) verify = Execute(blocks[i], verify, result[i] - '0');
        Require(verify.Z == 0, "Model failed ALU verification");
        return result;
    }

    public static string Day25(string input, int part)
    {
        var rows = Lines(input);
        Require(rows.Length > 0 && rows[0].Length > 0 && rows.All(r => r.Length == rows[0].Length && r.All(c => c is '.' or '>' or 'v')));
        int h = rows.Length, w = rows[0].Length;
        string state = string.Concat(rows);
        var seen = new HashSet<string> { state };
        for (BigInteger step = 1; ; step++)
        {
            bool moved = false;
            var east = state.ToCharArray();
            for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
                if (state[y * w + x] == '>' && state[y * w + (x + 1) % w] == '.')
                { east[y * w + x] = '.'; east[y * w + (x + 1) % w] = '>'; moved = true; }
            var south = (char[])east.Clone();
            for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
                if (east[y * w + x] == 'v' && east[((y + 1) % h) * w + x] == '.')
                { south[y * w + x] = '.'; south[((y + 1) % h) * w + x] = 'v'; moved = true; }
            if (!moved) return step.ToString();
            state = new(south);
            Require(seen.Add(state), "Sea cucumbers enter a nonsettling cycle");
        }
    }

    public static string Solve(int day, int part, string input)
    {
        Require(day is >= 1 and <= 25 && part is 1 or 2 && (day != 25 || part == 1));
        return day switch
        {
            1 => Day01(input, part),
            2 => Day02(input, part),
            3 => Day03(input, part),
            4 => Day04(input, part),
            5 => Day05(input, part),
            6 => Day06(input, part),
            7 => Day07(input, part),
            8 => Day08(input, part),
            9 => Day09(input, part),
            10 => Day10(input, part),
            11 => Day11(input, part),
            12 => Day12(input, part),
            13 => Day13(input, part),
            14 => Day14(input, part),
            15 => Day15(input, part),
            16 => Day16(input, part),
            17 => Day17(input, part),
            18 => Day18(input, part),
            19 => Day19(input, part),
            20 => Day20(input, part),
            21 => Day21(input, part),
            22 => Day22(input, part),
            23 => Day23(input, part),
            24 => Day24(input, part),
            25 => Day25(input, part),
            _ => throw new ArgumentException("Unknown puzzle")
        };
    }
}
