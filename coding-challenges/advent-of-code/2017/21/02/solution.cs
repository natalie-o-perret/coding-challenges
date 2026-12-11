#:project ../Solver.csproj
using System;
using System.IO;
if (Solver.CountPixels("../.# => ##./#../...\n.#./..#/### => #..#/..../..../#..#", 2) != 12) throw new Exception("Fractal test");
Console.WriteLine($"C#: {Solver.CountPixels(File.ReadAllText("../input.txt"), 18)}");
