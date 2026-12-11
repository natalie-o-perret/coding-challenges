#:project ../solver/solver.csproj
if (Solver.Solve("1,0\n1,1\n1,2", 1, 3, 2) != "4" || Solver.Solve("0,0", 1, 3, 1) != "-1") throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 1, 71, 1024)}");
