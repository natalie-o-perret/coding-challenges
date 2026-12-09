#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day18.Solve("0,0,0\n1,0,0", 1) == 10);
Console.WriteLine($"C#: {Day18.Solve(File.ReadAllText("../input.txt"), 1)}");
