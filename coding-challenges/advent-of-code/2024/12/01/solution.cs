#:project ../native/solver.csproj
if (Solver.Solve("AAAA\nBBCD\nBBCC\nEEEC", false) != 140) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), false)}");
