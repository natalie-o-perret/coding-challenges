#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day02(input, 1);
Debug.Assert(Solve("down 3\nforward 2\nup 1") == "4");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
