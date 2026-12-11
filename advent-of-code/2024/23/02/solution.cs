#:project ../solver/solver.csproj
if (Solver.Solve("a-b\nb-c\nc-a\nc-d", 2) != "a,b,c") throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
