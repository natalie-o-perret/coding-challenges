#:project ../Solver.csproj
using System;
using System.IO;
if (Solver.Infect("..#\n#..\n...", 7, false) != 5 || Solver.Infect("..#\n#..\n...", 100, true) != 26) throw new Exception("Virus test");
Console.WriteLine($"C#: {Solver.Infect(File.ReadAllText("../input.txt"), 10000000, true)}");
