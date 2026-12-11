#:project ../solver/solver.csproj
Tree.Checks();
Console.WriteLine($"C#: {Tree.Solve(File.ReadAllText("../input.txt")).Value}");
