#:project ../lib/Solver.csproj
Solver.Checks();
Console.WriteLine($"C#: {Solver.Alignment(Solver.Parse(File.ReadAllText("../input.txt")))}");
