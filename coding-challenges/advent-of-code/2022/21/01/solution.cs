#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day21.Solve("root: a / b\na: 9007199254740994\nb: 2", 1) == 4503599627370497);
Console.WriteLine($"C#: {Day21.Solve(File.ReadAllText("../input.txt"), 1)}");
