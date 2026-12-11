#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day17(input, 1);
Debug.Assert(Solve("target area: x=-30..-20, y=-10..-5") == "45");
Debug.Assert(Solve("target area: x=1..1, y=2..2") == "3");
Debug.Assert(Puzzles.Rejects(() => Solve("target area: x=1..1, y=0..0")));
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
