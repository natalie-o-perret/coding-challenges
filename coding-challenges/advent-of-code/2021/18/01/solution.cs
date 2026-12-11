#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day18(input, 1);
Debug.Assert(Solve("[1,2]\n[[3,4],5]") == "143");
Debug.Assert(Solve("[[1,2],[[3,4],5]]") == "143");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
