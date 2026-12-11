#:project ../lib/Solver.csproj
Solver.Checks();
var points = Solver.Parse(File.ReadAllText("../input.txt"));
Console.WriteLine($"C#: {Solver.Render(points, Solver.Alignment(points))}");
