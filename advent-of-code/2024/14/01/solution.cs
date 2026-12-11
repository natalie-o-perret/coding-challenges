#:project ../native/solver.csproj
if (Solver.Solve("p=0,0 v=0,0", false) != 0) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), false)}");
