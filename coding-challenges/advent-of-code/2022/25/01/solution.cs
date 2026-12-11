#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day25.Solve("2\n2") == "1-");
System.Diagnostics.Debug.Assert(Day25.Solve("=\n=") == "-1");
Console.WriteLine($"C#: {Day25.Solve(File.ReadAllText("../input.txt"), 1)}");
