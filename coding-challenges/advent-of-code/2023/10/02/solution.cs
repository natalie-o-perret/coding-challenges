#:project ../../csharp/Aoc2023.csproj
using Aoc2023;

static string Solve(string source) => Solver.Solve(10, 2, source);
Solver.Check(10, 2);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
