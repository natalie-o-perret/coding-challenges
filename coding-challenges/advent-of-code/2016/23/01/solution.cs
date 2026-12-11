#:project ../../common/Aoc2016.csproj
using System.Diagnostics;
using Aoc2016;

static long Solve(string text) => Assembunny.Run(text, 7);
Assembunny.SelfTest();
Debug.Assert(Solve("inc a") == 8);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
