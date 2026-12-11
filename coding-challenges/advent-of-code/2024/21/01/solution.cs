#:project ../solver/solver.csproj
if (Solver.Solve("029A", 2) != 1972 || Solver.Solve("029A\n980A\n179A\n456A\n379A", 2) != 126384) throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
