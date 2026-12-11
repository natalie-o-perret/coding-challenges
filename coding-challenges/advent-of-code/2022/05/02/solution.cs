#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day05.Solve("[A]    \n[B] [C]\n 1   2 \n\nmove 2 from 1 to 2\nmove 1 from 2 to 1", 2) == "AB");
Console.WriteLine($"C#: {Day05.Solve(File.ReadAllText("../input.txt"), 2)}");
