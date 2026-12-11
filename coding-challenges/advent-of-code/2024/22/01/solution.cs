#:project ../solver/solver.csproj
if (Solver.Step(123) != 15887950 || Solver.Solve("1\n10\n100\n2024", 1) != 37327623) throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 1)}");
