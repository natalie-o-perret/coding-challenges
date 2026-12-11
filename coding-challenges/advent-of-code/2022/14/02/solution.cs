#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day14.Solve("498,4 -> 498,6 -> 496,6\n503,4 -> 502,4 -> 502,9 -> 494,9", 2) == 93);
Console.WriteLine($"C#: {Day14.Solve(File.ReadAllText("../input.txt"), 2)}");
