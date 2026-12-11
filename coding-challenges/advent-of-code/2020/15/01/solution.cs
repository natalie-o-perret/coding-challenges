#:project ../Solver.csproj
Solver.Check();
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2020)}");
