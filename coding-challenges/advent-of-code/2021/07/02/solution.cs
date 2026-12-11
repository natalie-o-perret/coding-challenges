#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day07(input, 2);
Debug.Assert(Solve("16,1,2,0,4,2,7,1,2,14") == "168");
Debug.Assert(Solve("-2,-1") == "1");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
