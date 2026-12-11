#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day12(input, 2);
Debug.Assert(Solve("start-a\na-b\na-end\nb-end") == "3");
Debug.Assert(Puzzles.Rejects(() => Solve("start-A\nA-B\nB-end")));
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
