using System;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

static long[][] Parse(string source) =>
    source
        .Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
        .Select(line =>
        {
            var m = Regex.Match(
                line,
                @"^\S+: capacity (-?\d+), durability (-?\d+), flavor (-?\d+), texture (-?\d+), calories (-?\d+)$"
            );
            if (!m.Success)
                throw new ArgumentException("Invalid ingredient");
            return Enumerable.Range(1, 5).Select(i => long.Parse(m.Groups[i].Value)).ToArray();
        })
        .ToArray();

static long BestScore(long[][] ingredients, bool requireCalories)
{
    if (ingredients.Length == 0 || ingredients.Any(ingredient => ingredient.Length != 5))
        throw new ArgumentException("Invalid ingredients");
    long Search(int index, int remaining, long[] totals)
    {
        long[] Add(int amount) =>
            totals.Select((total, i) => total + amount * ingredients[index][i]).ToArray();
        if (index == ingredients.Length - 1)
        {
            var combined = Add(remaining);
            if (requireCalories && combined[4] != 500)
                return 0;
            return combined.Take(4).Aggregate(1L, (score, total) => score * Math.Max(0, total));
        }
        long best = 0;
        for (int amount = 0; amount <= remaining; amount++)
            best = Math.Max(best, Search(index + 1, remaining - amount, Add(amount)));
        return best;
    }
    return Search(0, 100, new long[5]);
}

static void Check(bool condition)
{
    if (!condition)
        throw new Exception("Assertion failed");
}

var sample = Parse(
    "Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8\nCinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3"
);
Check(BestScore(sample, false) == 62842880);
Check(BestScore(sample, true) == 57600000);
foreach (bool constrained in new[] { false, true })
{
    Check(
        BestScore(
            [
                [-1, -1, -1, -1, 5],
                [1, 1, 1, 1, 5],
            ],
            constrained
        ) == 100000000
    );
    Check(
        BestScore(
            [
                [1, 1, 1, 1, 5],
                [1, 1, 1, 1, 5],
                [1, 1, 1, 1, 5],
            ],
            constrained
        ) == 100000000
    );
    Check(
        BestScore(
            [
                [-1, -1, 1, 1, 5],
            ],
            constrained
        ) == 0
    );
}
Check(
    BestScore(
        [
            [1, 1, 1, 1, 4],
        ],
        true
    ) == 0
);
Check(
    BestScore(
        [
            [1, 1, 1, 1, 4],
        ],
        false
    ) == 100000000
);
bool rejected = false;
try
{
    BestScore([], false);
}
catch (ArgumentException)
{
    rejected = true;
}
Check(rejected);

Console.WriteLine($"C#: {BestScore(Parse(File.ReadAllText("../input.txt")), false)}");
