#:project ../solver/solver.csproj
if (!(Solver.Run([3, 3, 0, 5, 4, 3, 6, 0], 1, 0, 0, 20)?.SequenceEqual([1]) ?? false)) throw new Exception("assert odd jump");
if (!(Solver.Run([0, 1, 5, 4, 3, 0], 729, 0, 0, 20)?.SequenceEqual([4, 6, 3, 5, 6, 3, 5, 2, 1, 0]) ?? false) || !(Solver.Run([6, 1, 7, 2, 4, 0, 1, 3, 2, 5, 5, 5], 20, 0, 0, 20)?.SequenceEqual([4]) ?? false) || Solver.Run([3, 0], 1, 0, 0, 20) != null) throw new Exception("assert");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 1)}");
