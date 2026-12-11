#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day03(input, 2);
Debug.Assert(Solve("001\n111\n101") == "7");
Debug.Assert(Solve("11\n11") == "9");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
