#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day09.Solve("R 4\nU 4\nL 3\nD 1\nR 4\nD 1\nL 5\nR 2", 1) == 13);
Console.WriteLine($"C#: {Day09.Solve(File.ReadAllText("../input.txt"), 1)}");
