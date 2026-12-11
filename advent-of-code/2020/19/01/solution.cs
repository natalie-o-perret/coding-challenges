#:project ../solver.csproj
Solver.Check();
System.Console.WriteLine($"C#: {Solver.Solve(System.IO.File.ReadAllText("../input.txt"), 1)}");
