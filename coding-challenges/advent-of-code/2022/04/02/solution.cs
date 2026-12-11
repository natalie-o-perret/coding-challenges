#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day04.Solve("2-8,3-7\n2-4,4-6\n1-1,2-2", 2) == 2);
Console.WriteLine($"C#: {Day04.Solve(File.ReadAllText("../input.txt"), 2)}");
