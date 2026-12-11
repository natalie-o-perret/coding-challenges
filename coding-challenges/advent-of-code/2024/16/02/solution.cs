#:project ../native/solver.csproj
if (Solver.Solve("#######\n#.....#\n#S#.#E#\n#.....#\n#######", true) != 12) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), true)}");
