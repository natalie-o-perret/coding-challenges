#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day07.Solve("$ cd /\n10 a\n$ cd b\n20 c\n$ ls\n20 c", 1) == 50);
Console.WriteLine($"C#: {Day07.Solve(File.ReadAllText("../input.txt"), 1)}");
