#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.RegionCount(new[] { 0, 1, 129, 258 }) != 2 || Solver.RegionCount(new[] { 127, 128 }) != 2 || Solver.Solve("flqrgnkx", 2) != 1242) throw new Exception("self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 2)}");
