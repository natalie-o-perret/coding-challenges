#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day03.Solve("abac\nZZ", 1) == 53);
Console.WriteLine($"C#: {Day03.Solve(File.ReadAllText("../input.txt"), 1)}");
