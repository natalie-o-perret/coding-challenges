#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day21.Solve("root: a + b\na: c / humn\nb: 3\nc: 12\nhumn: 1", 2) == 4);
Console.WriteLine($"C#: {Day21.Solve(File.ReadAllText("../input.txt"), 2)}");
