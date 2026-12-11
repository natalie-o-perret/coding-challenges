#:project ../native/solver.csproj
if (Solver.Solve("0123456789", false) != 1 || Solver.Solve("000", true) != 0) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), false)}");
