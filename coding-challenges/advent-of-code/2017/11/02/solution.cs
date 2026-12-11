#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.Solve("ne,ne,sw,sw", 2) != 2 || Solver.Solve("ne,ne,ne", 2) != 3) throw new Exception("self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
