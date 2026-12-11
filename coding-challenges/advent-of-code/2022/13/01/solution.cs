#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day13.Solve("[]\n[1]\n\n[3]\n[2]", 1) == 1);
Console.WriteLine($"C#: {Day13.Solve(File.ReadAllText("../input.txt"), 1)}");
