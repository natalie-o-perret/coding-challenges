#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day11(input, 2);
Debug.Assert(Solve("0") == "10");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
