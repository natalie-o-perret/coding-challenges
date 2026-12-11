#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day20(input, 1);
string identity = new(Enumerable.Range(0, 512).Select(i => (i & 16) != 0 ? '#' : '.').ToArray());
Debug.Assert(Solve(identity + "\n\n#") == "1");
Debug.Assert(Puzzles.Enhance("#" + new string('.', 511) + "\n\n.", 2) == 0);
Debug.Assert(Puzzles.Rejects(() => Solve(new string('#', 512) + "\n\n.")));
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
