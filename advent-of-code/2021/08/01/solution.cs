#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day08(input, 1);
Debug.Assert(Solve("acedgfb cdfbe gcdfa fbcad dab cefabd cdfgeb eafb cagedb ab | cdfeb fcadb cdfeb cdbaf") == "0");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
