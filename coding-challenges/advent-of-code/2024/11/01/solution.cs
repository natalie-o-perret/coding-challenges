#:project ../native/solver.csproj
if (Solver.Solve("125 17", 25) != 55312 || Solver.Solve("1000", 1) != 2) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 25)}");
