#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day17.Solve("<", 2) == 2200000000000);
System.Diagnostics.Debug.Assert(Day17.Solve(">", 2) == 2600000000000);
System.Diagnostics.Debug.Assert(Day17.Solve(">>><<><>><<<>><>>><<<>>><<<><<<>><>><<>>", 2) == 1514285714288);
Console.WriteLine($"C#: {Day17.Solve(File.ReadAllText("../input.txt"), 2)}");
