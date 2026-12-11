#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day05(input, 1);
Debug.Assert(Solve("0,0 -> 2,0\n1,0 -> 1,2\n0,0 -> 2,2") == "1");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
