#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.Solve("0 <-> 2\n1 <-> 1\n2 <-> 0", 1) != 2) throw new Exception("self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 1)}");
