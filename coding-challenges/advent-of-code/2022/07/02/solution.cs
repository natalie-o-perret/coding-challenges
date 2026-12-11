#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day07.Solve("$ cd /\n50000000 a\n$ cd b\n20000000 c", 2) == 70000000);
Console.WriteLine($"C#: {Day07.Solve(File.ReadAllText("../input.txt"), 2)}");
