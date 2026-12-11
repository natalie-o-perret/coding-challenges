using System.Numerics;
namespace AoC2022;

public static class Day20
{
    public static BigInteger Solve(string input, int part)
    {
        var original = input.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select((s, i) => (id: i, value: BigInteger.Parse(s) * (part == 1 ? 1 : 811589153))).ToArray();
        if (original.Length < 2 || original.Count(p => p.value == 0) != 1) throw new ArgumentException("Need at least two numbers and exactly one zero");
        var mixed = original.ToList();
        for (int round = 0; round < (part == 1 ? 1 : 10); round++) foreach (var p in original)
        {
            int index = mixed.FindIndex(n => n.id == p.id); mixed.RemoveAt(index);
            int dest = (int)((index + p.value) % mixed.Count); if (dest < 0) dest += mixed.Count;
            mixed.Insert(dest, p);
        }
        int zero = mixed.FindIndex(p => p.value == 0);
        return new[] { 1000, 2000, 3000 }.Aggregate(BigInteger.Zero, (a, d) => a + mixed[(zero + d) % mixed.Count].value);
    }
}
