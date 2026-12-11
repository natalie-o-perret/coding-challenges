#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day02.Solve("A Y\nB X\nC Z", 2) == 12);
Console.WriteLine($"C#: {Day02.Solve(File.ReadAllText("../input.txt"), 2)}");
