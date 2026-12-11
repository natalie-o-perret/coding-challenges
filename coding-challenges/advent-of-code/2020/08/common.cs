using System.Numerics;
using System.Text.RegularExpressions;

public static class Day
{
    public static BigInteger Solve(string text, int part)
    {
        var code = text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n').Select(line =>
        {
            var m = Regex.Match(line, @"^(acc|jmp|nop) ([+-][0-9]+)$");
            if (!m.Success) throw new FormatException("Invalid instruction");
            return (Op: m.Groups[1].Value, N: BigInteger.Parse(m.Groups[2].Value));
        }).ToArray();
        (bool Done, BigInteger Acc, BigInteger Pc) Run(int flip)
        {
            var seen = new HashSet<BigInteger>();
            BigInteger pc = 0, acc = 0;
            while (pc >= 0 && pc < code.Length && seen.Add(pc))
            {
                var (op, n) = code[(int)pc];
                if (pc == flip) op = op == "jmp" ? "nop" : "jmp";
                if (op == "acc") acc += n;
                pc += op == "jmp" ? n : 1;
            }
            return (pc == code.Length, acc, pc);
        }
        if (part == 1)
        {
            var r = Run(-1);
            if (r.Pc < 0 || r.Pc > code.Length) throw new FormatException("Invalid program counter");
            return r.Acc;
        }
        for (int i = 0; i < code.Length; i++)
            if (code[i].Op != "acc")
            {
                var r = Run(i);
                if (r.Done) return r.Acc;
            }
        throw new InvalidOperationException("No repair");
    }
}
