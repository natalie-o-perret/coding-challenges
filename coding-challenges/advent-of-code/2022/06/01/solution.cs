#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day06.Solve("mjqjpqmgbljsphdztnvjfqwrcgsmlb", 1) == 7);
Console.WriteLine($"C#: {Day06.Solve(File.ReadAllText("../input.txt"), 1)}");
