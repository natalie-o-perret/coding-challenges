#:project ../../common/Aoc2017.csproj
using System;
using System.IO;

static string Solve(string source) => Convert.ToHexString(Knot.Hash(source.TrimEnd('\r', '\n'))).ToLowerInvariant();
if (Solve("") != "a2582a3a0e66e6e86e3812dcb672a272" || Solve("1,2,3\n") != "3efbe78a8d82f29979031a4aa0b16a9d") throw new Exception("self-check");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
