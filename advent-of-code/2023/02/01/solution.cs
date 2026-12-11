#:project ../../csharp/Aoc2023.csproj
using Aoc2023;

static string Solve(string source) => Solver.Solve(2, 1, source);
Solver.Check(2, 1);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
