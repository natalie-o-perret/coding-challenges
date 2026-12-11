#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day21(input, 1);
Debug.Assert(Solve("Player 1 starting position: 4\nPlayer 2 starting position: 8") == "739785");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
