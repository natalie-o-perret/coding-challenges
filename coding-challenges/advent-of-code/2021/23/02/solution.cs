#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day23(input, 2);
Debug.Assert(Solve("#############\n#...........#\n###A#B#C#D###\n  #A#B#C#D#\n  #A#B#C#D#\n  #A#B#C#D#\n  #########") == "0");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
