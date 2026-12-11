#:project ../native/solver.csproj
if (Solver.Solve("125 17", 75) != 65601038650482) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 75)}");
