#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day03(input, 1);
Debug.Assert(Solve("001\n111\n101") == "10");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
