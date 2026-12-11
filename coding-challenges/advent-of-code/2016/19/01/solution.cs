using System;
using System.IO;

static (long, long) Solve(long n)
{
    if (n < 1) throw new ArgumentException("Expected positive elf count");
    long p = 1, q = 1;
    while (p <= n / 2) p *= 2;
    while (q <= n / 3) q *= 3;
    return (checked(2 * (n - p) + 1), n == q ? n : n - q <= q ? n - q : checked((n - q) + (n - 2 * q)));
}
if (Solve(5) != (3, 2) || Solve(1) != (1, 1)) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(long.Parse(File.ReadAllText("../input.txt").Trim())).Item1}");
