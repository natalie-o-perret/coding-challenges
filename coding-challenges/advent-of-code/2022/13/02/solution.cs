#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day13.Solve("[[2]]\n[[6]]", 2) == 8);
Console.WriteLine($"C#: {Day13.Solve(File.ReadAllText("../input.txt"), 2)}");
