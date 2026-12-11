#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day24(input, 1);
Debug.Assert(Solve("inp z\nmod z 2") == "8");
Debug.Assert(Solve("add z 5\ninp x\nadd z x\nmod z 3") == "7");
Debug.Assert(Solve("inp z\ninp x\nmul z 3\neql z x") == "99");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
