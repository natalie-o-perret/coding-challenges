#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day08.Solve("30373\n25512\n65332\n33549\n35390", 1) == 21);
Console.WriteLine($"C#: {Day08.Solve(File.ReadAllText("../input.txt"), 1)}");
