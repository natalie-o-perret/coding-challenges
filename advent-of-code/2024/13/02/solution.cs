#:project ../native/solver.csproj
if (Solver.Solve("Button A: X+1, Y+0\nButton B: X+0, Y+1\nPrize: X=2, Y=3", true) != 40000000000009) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), true)}");
