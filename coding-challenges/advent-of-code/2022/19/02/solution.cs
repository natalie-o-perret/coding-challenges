#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day19.Geodes([[4, 0, 0], [2, 0, 0], [3, 14, 0], [2, 0, 7]], 32) == 56);
Console.WriteLine($"C#: {Day19.Solve(File.ReadAllText("../input.txt"), 2)}");
