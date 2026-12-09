#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day14(input, 1);
Debug.Assert(Puzzles.Polymer("AAA\n\nAA -> A", 2) == 0);
Debug.Assert(Solve("AB\n\nAB -> C") == "0");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
