#:project ../solver/solver.csproj
if (Solver.LoopShift([0, 3, 5, 4, 3, 0]) != 3 || Solver.LoopShift([1, 0, 0, 3, 5, 4, 3, 0]) != 0 || Solver.Quine([0, 3, 5, 4, 3, 0], 0, 0) != 117440) throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
