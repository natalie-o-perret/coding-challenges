#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day14(input, 2);
Debug.Assert(Puzzles.Polymer("A", 40) == 0);
Debug.Assert(Solve("AB\n\nAB -> A") == "40");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
