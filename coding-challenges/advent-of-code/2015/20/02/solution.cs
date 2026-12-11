using System;
using System.IO;
using System.Linq;

static long Parse(string text)
{
    text = text.Trim();
    if (
        text.Length == 0
        || text.Any(c => c < '0' || c > '9')
        || !long.TryParse(text, out long value)
        || value <= 0
    )
        throw new ArgumentException("Expected one positive integer");
    return value;
}

static long[] Sieve(int limit, long factor, int cap)
{
    var houses = new long[checked(limit + 1)];
    for (int elf = 1; elf <= limit; elf++)
    {
        int last = cap == 0 ? limit : (int)Math.Min(limit, (long)elf * cap);
        for (long house = elf; house <= last; house += elf)
            houses[house] = checked(houses[house] + factor * elf);
    }
    return houses;
}

static int Solve(long target, long factor, int cap)
{
    if (target <= 0)
        throw new ArgumentException("Target must be positive");
    // The house's own elf guarantees a result within this bound.
    int bound = checked((int)((target - 1) / factor + 1));
    return Array.FindIndex(Sieve(bound, factor, cap), presents => presents >= target);
}

static void Check(bool condition)
{
    if (!condition)
        throw new Exception("Self-check failed");
}

Check(Solve(150, 10, 0) == 8 && Solve(150, 11, 50) == 8);
foreach (var (factor, cap) in new[] { (10L, 0), (11L, 50) })
{
    var houses = Sieve(100, factor, cap);
    for (int house = 1; house <= 100; house++)
        Check(
            houses[house]
                == factor
                    * Enumerable
                        .Range(1, house)
                        .Where(elf => house % elf == 0 && (cap == 0 || house / elf <= cap))
                        .Sum()
        );
    foreach (long target in new[] { 1, factor, factor + 1, 149, 150, 151, 910, 1001 })
        Check(Solve(target, factor, cap) == Array.FindIndex(houses, n => n >= target));
}
Check(Sieve(51, 11, 50)[51] == 781);
Check(Sieve(50, 11, 50)[50] == 1023);
Check(Sieve(36, 10, 0)[36] == 910);
foreach (string invalid in new[] { "", "0", "-1", "+1", "1 2", "1.5" })
{
    bool rejected = false;
    try
    {
        Parse(invalid);
    }
    catch (ArgumentException)
    {
        rejected = true;
    }
    Check(rejected);
}
Console.WriteLine($"C#: {Solve(Parse(File.ReadAllText("../input.txt")), 11, 50)}");
