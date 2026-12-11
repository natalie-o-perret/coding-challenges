#:project ../solver.csproj
Puzzle.Check();
int Solve(string source) => Puzzle.Solve(source).Item2;
System.Console.WriteLine($"C#: {Solve(System.IO.File.ReadAllText("../input.txt"))}");
