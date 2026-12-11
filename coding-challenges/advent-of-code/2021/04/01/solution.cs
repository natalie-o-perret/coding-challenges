#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day04(input, 1);
Debug.Assert(Solve("1,2,3,4,5\n\n1 2 3 4 5\n6 7 8 9 10\n11 12 13 14 15\n16 17 18 19 20\n21 22 23 24 25") == "1550");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
