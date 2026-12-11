#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day16(input, 2);
Debug.Assert(Solve("C200B40A82") == "3");
Debug.Assert(Solve("9C0141080250320F1802104A08") == "1");
Debug.Assert(Puzzles.Rejects(() => Solve("D2FE29")));
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
