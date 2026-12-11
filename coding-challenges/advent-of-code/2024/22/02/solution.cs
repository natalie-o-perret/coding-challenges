#:project ../solver/solver.csproj
if (Solver.Solve("1\n2\n3\n2024", 2) != 23) throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
