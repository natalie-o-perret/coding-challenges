#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day19(input, 2);
Debug.Assert(Solve("--- scanner 0 ---\n0,0,0") == "0");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
