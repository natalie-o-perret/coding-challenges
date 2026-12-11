#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.Judge(65, 8921, 5, 1, 1) != 1 || Solver.Judge(65, 8921, 1056, 4, 8) != 1) throw new Exception("self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
