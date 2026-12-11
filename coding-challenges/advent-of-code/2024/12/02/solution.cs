#:project ../native/solver.csproj
if (Solver.Solve("AAAA\nBBCD\nBBCC\nEEEC", true) != 80 || Solver.Solve("AAA\nABA\nAAA", true) != 68) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), true)}");
