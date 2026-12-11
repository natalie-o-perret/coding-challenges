#:project ../solver/Day.csproj
Solver.SelfTest();
System.Console.WriteLine($"C#: {Solver.Solve(System.IO.File.ReadAllText("../input.txt"), 1)}");
