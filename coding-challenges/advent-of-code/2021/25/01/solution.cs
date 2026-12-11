#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day25(input, 1);
Debug.Assert(Solve(".") == "1");
Debug.Assert(Puzzles.Rejects(() => Solve(">.")));
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
