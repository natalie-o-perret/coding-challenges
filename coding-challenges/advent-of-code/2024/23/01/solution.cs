#:project ../solver/solver.csproj
if (Solver.Solve("ta-a\na-b\nb-ta", 1) != "1") throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 1)}");
