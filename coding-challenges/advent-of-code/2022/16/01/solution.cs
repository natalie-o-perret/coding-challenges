#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day16.Solve("Valve AA has flow rate=0; tunnel leads to valve BB\nValve BB has flow rate=3; tunnel leads to valve AA", 1) == 84);
Console.WriteLine($"C#: {Day16.Solve(File.ReadAllText("../input.txt"), 1)}");
