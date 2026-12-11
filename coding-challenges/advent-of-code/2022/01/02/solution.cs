#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day01.Solve("1\n2\n\n4\n\n5", 2) == 12);
Console.WriteLine($"C#: {Day01.Solve(File.ReadAllText("../input.txt"), 2)}");
