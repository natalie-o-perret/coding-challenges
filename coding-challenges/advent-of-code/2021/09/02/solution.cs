#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day09(input, 2);
Debug.Assert(Solve("2199943210\n3987894921\n9856789892\n8767896789\n9899965678") == "1134");
Debug.Assert(Solve("0122109012") == "27");
Debug.Assert(Solve("01221012210") == "45");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
