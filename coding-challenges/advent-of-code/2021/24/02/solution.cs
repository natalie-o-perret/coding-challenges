#:project ../../csharp/Aoc2021.csproj
using Advent2021;
using System.Diagnostics;
static string Solve(string input) => Puzzles.Day24(input, 2);
Debug.Assert(Solve("inp z\nmod z 2") == "2");
Debug.Assert(Solve("add z 5\ninp x\nadd z x\nmod z 3") == "1");
Debug.Assert(Solve("inp z\ninp x\nmul z 3\neql z x") == "11");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
