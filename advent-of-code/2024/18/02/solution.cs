#:project ../solver/solver.csproj
if (Solver.Solve("1,0\n1,1\n1,2", 2, 3, 0) != "1,2" || Solver.Solve("0,0", 2, 3, 0) != "0,0") throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2, 71, 1024)}");
