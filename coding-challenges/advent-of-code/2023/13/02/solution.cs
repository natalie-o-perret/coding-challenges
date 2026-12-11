#:project ../../csharp/Aoc2023.csproj
using Aoc2023;

static string Solve(string source) => Solver.Solve(13, 2, source);
Solver.Check(13, 2);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
