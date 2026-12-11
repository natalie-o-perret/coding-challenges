#:project ../native/solver.csproj
if (Solver.Solve("#####\n#@O.#\n#####\n\n>>", true) != 105 || Solver.Solve("#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^", true) != 204) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), true)}");
