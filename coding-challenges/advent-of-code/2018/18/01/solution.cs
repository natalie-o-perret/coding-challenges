#:project ../solver.csproj
Puzzle.Check();
long Solve(string source) => Puzzle.Solve(source, 10);
System.Console.WriteLine($"C#: {Solve(System.IO.File.ReadAllText("../input.txt"))}");
