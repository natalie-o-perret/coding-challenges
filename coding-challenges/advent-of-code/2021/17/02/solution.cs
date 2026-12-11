#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day17(input, 2);
Debug.Assert(Solve("target area: x=20..30, y=-10..-5") == "112");
Debug.Assert(Solve("target area: x=2..2, y=0..0") == "1");
Debug.Assert(Puzzles.Rejects(() => Solve("target area: x=0..0, y=0..0")));
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
