#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day10(input, 2);
Debug.Assert(Solve("([])\n([\n(]") == "11");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
