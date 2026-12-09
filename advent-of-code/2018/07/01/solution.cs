#:project ../solver/solver.csproj
Steps.Checks();
Console.WriteLine($"C#: {Steps.Solve(File.ReadAllText("../input.txt")).Order}");
