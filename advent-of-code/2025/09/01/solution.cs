#:project ../solver.csproj
Solver.SelfTest();
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), false)}");
