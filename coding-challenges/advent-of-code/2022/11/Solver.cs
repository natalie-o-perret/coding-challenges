using System.Numerics;
using System.Text.RegularExpressions;
namespace AoC2022;

public static class Day11
{
    public static BigInteger Solve(string input, int part)
    {
        var blocks = input.Replace("\r", "").Trim().Split("\n\n");
        var queues = new List<Queue<BigInteger>>();
        var ops = new List<(char op, BigInteger? operand, BigInteger divisor, int yes, int no)>();
        foreach (var block in blocks)
        {
            var l = block.Split('\n');
            queues.Add(new Queue<BigInteger>(Regex.Matches(l[1], @"\d+").Select(m => BigInteger.Parse(m.Value))));
            var op = l[2].Trim().Split(' ');
            ops.Add((op[^2][0], op[^1] == "old" ? null : BigInteger.Parse(op[^1]), BigInteger.Parse(Regex.Match(l[3], @"\d+").Value), int.Parse(Regex.Match(l[4], @"\d+").Value), int.Parse(Regex.Match(l[5], @"\d+").Value)));
        }
        var counts = new BigInteger[queues.Count];
        BigInteger modulus = ops.Aggregate(BigInteger.One, (a, o) => a / BigInteger.GreatestCommonDivisor(a, o.divisor) * o.divisor);
        for (int round = 0; round < (part == 1 ? 20 : 10000); round++)
            for (int i = 0; i < queues.Count; i++)
                while (queues[i].TryDequeue(out var old))
                {
                    var o = ops[i];
                    BigInteger rhs = o.operand ?? old;
                    BigInteger value = o.op switch { '+' => old + rhs, '*' => old * rhs, _ => throw new FormatException() };
                    value = part == 1 ? value / 3 : value % modulus;
                    queues[value % o.divisor == 0 ? o.yes : o.no].Enqueue(value);
                    counts[i]++;
                }
        return counts.OrderDescending().Take(2).Aggregate(BigInteger.One, (a, b) => a * b);
    }
}
