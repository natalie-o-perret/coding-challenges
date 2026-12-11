#:project ../native/solver.csproj
if (Solver.Solve("#####\n#@O.#\n#####\n\n>", false) != 103) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), false)}");
