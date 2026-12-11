#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day12.Solve("Sabqponm\nabcryxxl\naccszExk\nacctuvwj\nabdefghi", 1) == 31);
Console.WriteLine($"C#: {Day12.Solve(File.ReadAllText("../input.txt"), 1)}");
