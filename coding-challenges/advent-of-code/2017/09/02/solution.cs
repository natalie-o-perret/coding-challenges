#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.Solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 2) != 8 || Solver.Solve("<{o\"i!a,<{i<a>", 2) != 10) throw new Exception("self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
