#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day01(input, 1);
Debug.Assert(Solve("1\n2\n2\n3") == "2");
Debug.Assert(Solve("") == "0");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
