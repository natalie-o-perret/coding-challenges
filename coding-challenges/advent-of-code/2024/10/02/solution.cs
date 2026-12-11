#:project ../native/solver.csproj
if (Solver.Solve("0123456789", true) != 1) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), true)}");
