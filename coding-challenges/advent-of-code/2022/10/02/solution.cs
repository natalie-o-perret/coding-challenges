#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day10.Solve(string.Join('\n', Enumerable.Repeat("noop", 41)), 2) == "###.....................................\n#");
Console.WriteLine($"C#: {Day10.Solve(File.ReadAllText("../input.txt"), 2)}");
