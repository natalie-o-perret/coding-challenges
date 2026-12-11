#:project ../core/Guards.csproj
using System;
using System.IO;

if (
    Guards.Solve(Guards.Sample, 2) != 792
    || Guards.Solve("[1518-01-01 00:00] Guard #1 begins shift", 2) != 0
)
    throw new Exception("Assertion");
Console.WriteLine($"C#: {Guards.Solve(File.ReadAllText("../input.txt"), 2)}");
