#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day10.Solve(string.Join('\n', Enumerable.Repeat("noop", 20)), 1) == "20");
Console.WriteLine($"C#: {Day10.Solve(File.ReadAllText("../input.txt"), 1)}");
