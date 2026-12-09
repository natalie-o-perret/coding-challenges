#:project ../native/solver.csproj
if (Solver.Solve("Button A: X+2, Y+2\nButton B: X+1, Y+1\nPrize: X=4, Y=4", false) != 4) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), false)}");
