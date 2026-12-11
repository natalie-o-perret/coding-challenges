#:project ../native/solver.csproj
if (Solver.Solve("p=0,0 v=1,0\np=15,0 v=-1,0", true) != 7) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), true)}");
