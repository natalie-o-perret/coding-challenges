#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.Solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 1) != 9 || Solver.Solve("{{<!!>},{<!!>}}", 2) != 0) throw new Exception("self-check");
if (Solver.Solve(new string('{', 70000) + new string('}', 70000), 1) != 2450035000L) throw new Exception("large score self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 1)}");
