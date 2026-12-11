using System.Diagnostics;
using System.Globalization;

namespace Aoc2016;

public static class Assembunny
{
    private record Instruction(string Op, string X, string Y);
    private record State(long Ip, long A, long B, long C, long D, int Expected, string Code);

    private static int Register(string x) => x.Length == 1 && x[0] is >= 'a' and <= 'd' ? x[0] - 'a' : -1;

    private static Instruction[] Parse(string text)
    {
        var result = new List<Instruction>();
        foreach (var line in text.Split('\n', StringSplitOptions.RemoveEmptyEntries))
        {
            var words = line.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
            if (words.Length == 0) continue;
            var count = words[0] switch
            {
                "cpy" or "jnz" => 3,
                "inc" or "dec" or "tgl" or "out" => 2,
                _ => throw new FormatException($"Unknown instruction: {line}")
            };
            if (words.Length != count) throw new FormatException($"Invalid instruction: {line}");
            foreach (var word in words.Skip(1))
                if (Register(word) < 0 && !long.TryParse(word, CultureInfo.InvariantCulture, out _))
                    throw new FormatException($"Invalid operand: {word}");
            result.Add(new(words[0], words[1], count == 3 ? words[2] : ""));
        }
        if (result.Count == 0) throw new FormatException("Empty program");
        return result.ToArray();
    }

    private static (long Value, bool Clock) Execute(string text, long initialA, long initialC, bool clock, bool optimise = true)
    {
        var code = Parse(text);
        long[] registers = [initialA, 0, initialC, 0];
        long ip = 0, emitted = 0;
        var expected = 0;
        var seen = new Dictionary<State, long>();
        string Signature() => string.Join(";", code.Select(i => $"{i.Op} {i.X} {i.Y}"));
        var signature = Signature();
        long Value(string operand) => Register(operand) is var r && r >= 0
            ? registers[r] : long.Parse(operand, CultureInfo.InvariantCulture);
        while (ip >= 0 && ip < code.Length)
        {
            if (clock)
            {
                var state = new State(ip, registers[0], registers[1], registers[2], registers[3], expected, signature);
                if (seen.TryGetValue(state, out var previous)) return (registers[0], emitted > previous);
                seen.Add(state, emitted);
            }
            var pc = (int)ip;
            if (optimise && pc + 5 < code.Length)
            {
                var p = code[pc]; var q = code[pc + 1]; var r = code[pc + 2];
                var s = code[pc + 3]; var t = code[pc + 4]; var u = code[pc + 5];
                var a = Register(q.X); var b = Register(r.X); var d = Register(t.X);
                if (p.Op == "cpy" && q.Op == "inc" && r.Op == "dec" && t.Op == "dec"
                    && s == new Instruction("jnz", r.X, "-2") && u == new Instruction("jnz", t.X, "-5")
                    && p.Y == r.X && a >= 0 && b >= 0 && d >= 0 && a != b && b != d && a != d
                    && p.X != q.X && p.X != r.X && p.X != t.X && Value(p.X) > 0 && registers[d] > 0)
                {
                    // Match the current code and distinct counters before collapsing a terminating loop.
                    registers[a] += Value(p.X) * registers[d];
                    registers[b] = registers[d] = 0;
                    ip += 6;
                    continue;
                }
            }
            if (optimise && pc + 2 < code.Length)
            {
                var p = code[pc]; var q = code[pc + 1]; var r = code[pc + 2];
                var a = Register(p.X); var b = Register(q.X);
                if (p.Op == "inc" && q.Op == "dec" && r == new Instruction("jnz", q.X, "-2")
                    && a >= 0 && b >= 0 && a != b && registers[b] > 0)
                {
                    registers[a] += registers[b];
                    registers[b] = 0;
                    ip += 3;
                    continue;
                }
            }
            var instruction = code[pc];
            var destination = Register(instruction.Y);
            var source = Register(instruction.X);
            long jump = 1;
            switch (instruction.Op)
            {
                case "cpy" when destination >= 0: registers[destination] = Value(instruction.X); break;
                case "inc" when source >= 0: registers[source]++; break;
                case "dec" when source >= 0: registers[source]--; break;
                case "jnz" when Value(instruction.X) != 0: jump = Value(instruction.Y); break;
                case "tgl":
                    var delta = Value(instruction.X);
                    if (delta >= -ip && delta < code.Length - ip)
                    {
                        var target = ip + delta;
                        var old = code[(int)target];
                        var op = old.Y.Length == 0 ? (old.Op == "inc" ? "dec" : "inc") : (old.Op == "jnz" ? "cpy" : "jnz");
                        code[(int)target] = old with { Op = op };
                        signature = Signature();
                    }
                    break;
                case "out" when clock:
                    if (Value(instruction.X) != expected) return (registers[0], false);
                    expected = 1 - expected;
                    emitted++;
                    break;
            }
            if (jump < -ip || jump >= code.Length - ip) return (registers[0], false);
            ip += jump;
        }
        return (registers[0], false);
    }

    public static long Run(string text, long initialA = 0, long initialC = 0) => Execute(text, initialA, initialC, false).Value;
    public static long Solve(string text, long initialC) => Run(text, initialC: initialC);
    public static bool IsClock(string text, long seed) => Execute(text, seed, 0, true).Clock;
    public static long ClockSeed(string text)
    {
        long seed = 1;
        while (!IsClock(text, seed)) seed++;
        return seed;
    }

    public static void SelfTest()
    {
        Debug.Assert(Solve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0) == 42);
        Debug.Assert(Run("cpy 2 a\ntgl a\ntgl a\ntgl a\ncpy 1 a\ndec a\ndec a") == 3);
        Debug.Assert(Run("cpy 1 2\ninc 2\ninc a") == 1);
        Debug.Assert(Run("inc a\ntgl 9223372036854775807\ninc a\njnz 1 9223372036854775807") == 2);
        foreach (var code in new[] {
            "cpy 3 b\ncpy 2 d\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5",
            "cpy 2 b\ncpy 2 d\ncpy b c\ninc b\ndec c\njnz c -2\ndec d\njnz d -5\ncpy b a",
            "cpy 3 b\ncpy 2 d\ntgl 2\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5" })
            Debug.Assert(Execute(code, 0, 0, false).Value == Execute(code, 0, 0, false, false).Value);
        Debug.Assert(IsClock("out 0\nout 1\njnz 1 -2", 1));
        Debug.Assert(!IsClock("out 0\nout 1", 1));
        Debug.Assert(!IsClock("out 0\nout 1\ntgl -2\njnz 1 -3", 1));
        Debug.Assert(!IsClock("jnz 1 0", 1));
        Debug.Assert(!IsClock("cpy 100 b\nout 0\nout 1\ndec b\njnz b -3\nout 0\nout 0", 1));
        Debug.Assert(ClockSeed("dec a\nout a\ninc a\nout a\njnz 1 -4") == 1);
        Debug.Assert(ClockSeed("out 0\nout 1\njnz 1 -2") == 1);
    }
}
