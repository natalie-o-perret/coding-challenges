#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.Solve("ne,ne,sw,sw", 1) != 0 || Solver.Solve("se,sw,se,sw,sw", 1) != 3) throw new Exception("self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 1)}");
