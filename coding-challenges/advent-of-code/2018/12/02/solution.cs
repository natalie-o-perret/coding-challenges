#:project ../lib/Solver.csproj
Solver.Checks();
var (state, rules) = Solver.Parse(File.ReadAllText("../input.txt"));
Console.WriteLine($"C#: {Solver.Grow(state, rules, 50000000000)}");
