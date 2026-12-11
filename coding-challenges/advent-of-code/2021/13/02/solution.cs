#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day13(input, 2);
Debug.Assert(Solve("0,0\n2,0\n0,2\n\nfold along x=1") == "#\n.\n#");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
