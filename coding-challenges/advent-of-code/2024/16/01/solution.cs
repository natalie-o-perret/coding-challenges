#:project ../native/solver.csproj
if (Solver.Solve("#####\n#S.E#\n#####", false) != 2 || Solver.Solve("#####\n#E.S#\n#####", false) != 2002) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), false)}");
