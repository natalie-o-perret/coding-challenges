#:project ../solver/solver.csproj
if (Solver.Solve("029A", 25) != 2379451789590 || Solver.Solve("029A\n980A\n179A\n456A\n379A", 25) != 154115708116294) throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 25)}");
