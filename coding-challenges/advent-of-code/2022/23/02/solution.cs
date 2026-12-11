#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day23.Solve("#", 2) == 1);
Console.WriteLine($"C#: {Day23.Solve(File.ReadAllText("../input.txt"), 2)}");
