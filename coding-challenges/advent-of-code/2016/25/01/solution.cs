#:project ../../common/Aoc2016.csproj
using System.Diagnostics;
using Aoc2016;

static long Solve(string text) => Assembunny.ClockSeed(text);
Assembunny.SelfTest();
Debug.Assert(Solve("dec a\nout a\ninc a\nout a\njnz 1 -4") == 1);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
