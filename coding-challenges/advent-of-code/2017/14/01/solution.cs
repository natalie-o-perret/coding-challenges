#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.Solve("flqrgnkx", 1) != 8108) throw new Exception("self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 1)}");
