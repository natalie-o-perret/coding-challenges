#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day06(input, 1);
Debug.Assert(Puzzles.Fish("3,4,3,1,2", 18) == 26);
Debug.Assert(Solve("3,4,3,1,2") == "5934");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
