#:project ../Solver.csproj
using System;
using System.IO;
if (Solver.Bridges("0/1\n0/1\n1/1") != (4, 4) || Solver.Bridges("0/9\n0/1\n1/1") != (9, 3)) throw new Exception("Bridge test");
if (Solver.Bridges("1/9223372036854775807") != (0, 0)) throw new Exception("Disconnected component test");
bool overflowVisible = false;
try { Solver.Bridges("0/9223372036854775807\n9223372036854775807/1"); }
catch (OverflowException) { overflowVisible = true; }
if (!overflowVisible) throw new Exception("Expected visible strength overflow");
Console.WriteLine($"C#: {Solver.Bridges(File.ReadAllText("../input.txt")).Strongest}");
