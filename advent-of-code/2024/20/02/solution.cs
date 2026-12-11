#:project ../solver/solver.csproj
if (Solver.Solve("S#E.\n....\n....", 20, 2) != 1) throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 20, 100)}");
