#:project ../../common/Aoc2017.csproj
using System;
using System.IO;
if (Vm.MulCount("set h 2\nmul h 3\nsub h -1") != 1 || Vm.Coprocessor("set h 2\nmul h 3\nsub h -1") != 7) throw new Exception("Coprocessor test");
Console.WriteLine($"C#: {Vm.Coprocessor(File.ReadAllText("../input.txt"))}");
