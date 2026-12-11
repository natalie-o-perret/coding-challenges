#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day20.Solve("1\n2\n-3\n3\n-2\n0\n4", 2) == 1623178306);
System.Diagnostics.Debug.Assert(Day20.Solve("1\n1\n-2\n0\n3\n-2\n4", 2) == -811589153);
Console.WriteLine($"C#: {Day20.Solve(File.ReadAllText("../input.txt"), 2)}");
