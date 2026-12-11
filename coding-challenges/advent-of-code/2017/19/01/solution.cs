#:project ../Solver.csproj
using System;
using System.IO;
if (Solver.Trace(" |\n A\n") != ("A", 2)) throw new Exception("Trace test");
Console.WriteLine($"C#: {Solver.Trace(File.ReadAllText("../input.txt")).Letters}");
