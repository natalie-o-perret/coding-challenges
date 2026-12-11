#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day15(input, 1);
Debug.Assert(Solve("1") == "0");
Debug.Assert(Solve("12\n21") == "3");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
