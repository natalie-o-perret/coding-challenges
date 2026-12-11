#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day03.Solve("ab\nac\nad", 2) == 1);
Console.WriteLine($"C#: {Day03.Solve(File.ReadAllText("../input.txt"), 2)}");
