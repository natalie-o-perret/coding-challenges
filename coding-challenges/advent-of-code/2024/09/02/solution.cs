#:project ../native/solver.csproj
if (Solver.Solve("2333133121414131402", true) != 2858 || Solver.Solve("12023", true) != 12) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), true)}");
