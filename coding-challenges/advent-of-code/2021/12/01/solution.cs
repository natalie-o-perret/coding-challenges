#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day12(input, 1);
Debug.Assert(Solve("start-A\nA-end\nstart-B\nB-C") == "1");
Debug.Assert(Puzzles.Rejects(() => Solve("start-A\nA-B\nB-end")));
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
