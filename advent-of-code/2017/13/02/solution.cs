#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.Solve("0: 3\n1: 2\n4: 4\n6: 4", 2) != 10 || Solver.Solve("1: 1", 2) != -1 || Solver.Solve("0: 2\n1: 2", 2) != -1) throw new Exception("self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
