#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day06(input, 2);
Debug.Assert(Puzzles.Fish("0", 1) == 2);
Debug.Assert(Solve("3,4,3,1,2") == "26984457539");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
