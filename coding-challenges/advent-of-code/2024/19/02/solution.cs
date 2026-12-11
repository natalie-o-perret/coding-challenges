#:project ../solver/solver.csproj
if (Solver.Solve("a, aa\n\naaa\nb", 2) != 3) throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
