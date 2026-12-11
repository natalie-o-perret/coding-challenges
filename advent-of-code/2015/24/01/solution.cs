using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Numerics;

BigInteger Solve(BigInteger[] input, int groups)
{
    if (input.Length == 0 || input.Any(w => w <= 0))
        throw new ArgumentException("Package weights must be positive");
    var weights = input.OrderDescending().ToArray();
    var total = weights.Aggregate(BigInteger.Zero, (a, b) => a + b);
    if (total % groups != 0)
        throw new ArgumentException("Total weight must be divisible by the group count");
    var target = total / groups;
    var used = new bool[weights.Length];
    var memo = new Dictionary<string, bool>();
    bool Partition(int left)
    {
        if (left == 1)
            return true;
        string key = string.Concat(used.Select(taken => taken ? '1' : '0'));
        if (memo.TryGetValue(key, out bool cached))
            return cached;
        int first = Array.FindIndex(used, taken => !taken);
        used[first] = true;
        bool Fill(int start, BigInteger need)
        {
            if (need == 0)
                return Partition(left - 1);
            if (
                weights
                    .Where((w, i) => i >= start && !used[i])
                    .Aggregate(BigInteger.Zero, (a, b) => a + b) < need
            )
                return false;
            BigInteger previous = 0;
            for (int i = start; i < weights.Length; i++)
            {
                var w = weights[i];
                if (used[i] || w > need || w == previous)
                    continue;
                previous = w;
                used[i] = true;
                bool possible = Fill(i + 1, need - w);
                used[i] = false;
                if (possible)
                    return true;
            }
            return false;
        }
        bool possible = weights[first] <= target && Fill(first + 1, target - weights[first]);
        used[first] = false;
        memo[key] = possible;
        return possible;
    }
    for (int size = 1; size <= weights.Length; size++)
    {
        BigInteger? best = null;
        void Choose(int start, int count, BigInteger need, BigInteger product)
        {
            if (count == 0)
            {
                if (need == 0 && Partition(groups - 1) && (best is null || product < best.Value))
                    best = product;
                return;
            }
            if (
                weights.Length - start < count
                || weights.Skip(start).Take(count).Aggregate(BigInteger.Zero, (a, b) => a + b)
                    < need
                || weights.TakeLast(count).Aggregate(BigInteger.Zero, (a, b) => a + b) > need
                || best is not null && product >= best.Value
            )
                return;
            BigInteger previous = 0;
            for (int i = start; i <= weights.Length - count; i++)
            {
                var w = weights[i];
                if (w > need || w == previous)
                    continue;
                previous = w;
                used[i] = true;
                Choose(i + 1, count - 1, need - w, product * w);
                used[i] = false;
            }
        }
        Choose(0, size, target, BigInteger.One);
        if (best is not null)
            return best.Value;
    }
    throw new ArgumentException("Packages cannot be partitioned into equal-weight groups");
}

void Check(bool condition)
{
    if (!condition)
        throw new Exception("Assertion failed");
}
BigInteger[] Weights(params long[] values) => values.Select(v => new BigInteger(v)).ToArray();
var sample = Weights(1, 2, 3, 4, 5, 7, 8, 9, 10, 11);
Check(Solve(sample, 3) == 99);
Check(Solve(sample, 4) == 44);
Check(Solve(Weights(1, 2, 3, 4, 5, 9, 10, 12, 14), 3) == 90);
Check(Solve(Weights(1, 1, 1, 1, 2, 2, 2, 2), 3) == 4);
Check(Solve(Weights(1, 1, 1, 1, 2, 2, 2, 2), 4) == 2);
Check(Solve(Enumerable.Repeat(BigInteger.One, 36).ToArray(), 3) == 1);
Check(Solve(Enumerable.Repeat(BigInteger.Pow(10, 12), 6).ToArray(), 3) == BigInteger.Pow(10, 24));
foreach (
    var invalid in new[]
    {
        Weights(),
        Weights(0, 1, 2),
        Weights(-1, 2, 2),
        Weights(1, 2, 4),
        Weights(1, 2, 3, 6),
    }
)
{
    bool rejected = false;
    try
    {
        Solve(invalid, 3);
    }
    catch (ArgumentException)
    {
        rejected = true;
    }
    Check(rejected);
}
var input = File.ReadAllText("../input.txt")
    .Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries)
    .Select(BigInteger.Parse)
    .ToArray();
Console.WriteLine($"C#: {Solve(input, 3)}");
