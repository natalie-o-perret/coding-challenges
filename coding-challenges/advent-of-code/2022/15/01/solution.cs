#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day15.Solve("Sensor at x=0, y=0: closest beacon is at x=3, y=0", 1, 0, 2) == 6);
Console.WriteLine($"C#: {Day15.Solve(File.ReadAllText("../input.txt"), 1)}");
