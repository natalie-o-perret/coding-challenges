#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day16(input, 1);
Debug.Assert(Solve("8A004A801A8002F478") == "16");
Debug.Assert(Puzzles.Rejects(() => Solve("D2FE2")));
Debug.Assert(Puzzles.Rejects(() => Solve("D2FE29")));
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
