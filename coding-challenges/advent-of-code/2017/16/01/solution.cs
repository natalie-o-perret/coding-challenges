#:project ../nativecs/nativecs.csproj
using System;
using System.IO;
if (Solver.Dance("s1,x3/4,pe/b", 5, 1) != "baedc" || Solver.Dance("s1,x3/4,pe/b", 5, 2) != "ceadb" || Solver.Dance("s1,x3/4,pe/b", 5, 1000000000) != "abcde") throw new Exception("self-check");
Console.WriteLine($"C#: {Solver.Solve(File.ReadAllText("../input.txt"), 1)}");
