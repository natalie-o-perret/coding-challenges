#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day01(input, 2);
Debug.Assert(Solve("1\n2\n3\n4\n5") == "2");
Debug.Assert(Solve("1\n2") == "0");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
