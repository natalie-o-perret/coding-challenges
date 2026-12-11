#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day11.Solve("Monkey 0:\n Starting items: 0\n Operation: new = old + 1\n Test: divisible by 2\n If true: throw to monkey 1\n If false: throw to monkey 0\n\nMonkey 1:\n Starting items:\n Operation: new = old + 0\n Test: divisible by 1\n If true: throw to monkey 0\n If false: throw to monkey 0", 2) == 200000000);
Console.WriteLine($"C#: {Day11.Solve(File.ReadAllText("../input.txt"), 2)}");
