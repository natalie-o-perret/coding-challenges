#:project ../../common/Aoc2016.csproj
using System;
using System.IO;
using Aoc2016;
if (Assembunny.Solve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0) != 42 || Assembunny.Solve("cpy c a", 1) != 1) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Assembunny.Solve(File.ReadAllText("../input.txt"), Path.GetFileName(Environment.CurrentDirectory) == "02" ? 1 : 0)}");
