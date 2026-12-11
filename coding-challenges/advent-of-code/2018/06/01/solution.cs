#:project ../core/Coordinates.csproj
using System;
using System.IO;

if (
    Coordinates.Solve("1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9", 1) != 17
    || Coordinates.Solve("0,0", 1) != 0
)
    throw new Exception("Assertion");
Console.WriteLine($"C#: {Coordinates.Solve(File.ReadAllText("../input.txt"), 1)}");
