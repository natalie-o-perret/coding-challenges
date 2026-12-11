#:project ../Solver.csproj
using System;
using System.IO;
if (Solver.Closest("p=<0,0,0>, v=<2,0,0>, a=<0,0,0>\np=<99999,0,0>, v=<1,0,0>, a=<0,0,0>") != 1) throw new Exception("Asymptotic test");
if (Solver.Survivors("p=<0,0,0>, v=<1,0,0>, a=<0,0,0>\np=<4000,0,0>, v=<-1,0,0>, a=<0,0,0>") != 0) throw new Exception("Late collision test");
Console.WriteLine($"C#: {Solver.Survivors(File.ReadAllText("../input.txt"))}");
