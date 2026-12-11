#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day22(input, 2);
Debug.Assert(Solve("on x=-51..-49,y=0..0,z=0..0\noff x=-50..-50,y=0..0,z=0..0") == "2");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
