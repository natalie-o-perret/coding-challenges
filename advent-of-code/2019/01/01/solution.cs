#:project ../puzzle.csproj
System.Diagnostics.Debug.Assert(Puzzle.Check());
Console.WriteLine($"C#: {Puzzle.Solve(File.ReadAllText("../input.txt"), 1)}");
