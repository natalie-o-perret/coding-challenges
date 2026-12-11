#:project ../core/Coordinates.csproj
using System;
using System.IO;

if (
    Coordinates.Solve("1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9", 2, 32) != 16
    || Coordinates.Solve("0,0", 2, 3) != 13
    || Coordinates.Solve("0,0\n100,100", 2, 10) != 0
)
    throw new Exception("Assertion");
Console.WriteLine($"C#: {Coordinates.Solve(File.ReadAllText("../input.txt"), 2)}");
