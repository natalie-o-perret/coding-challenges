#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day09.Solve("R 5\nU 8\nL 8\nD 3\nR 17\nD 10\nL 25\nU 20", 2) == 36);
Console.WriteLine($"C#: {Day09.Solve(File.ReadAllText("../input.txt"), 2)}");
