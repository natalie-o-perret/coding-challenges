#:project ../../common/Aoc2017.csproj
using System;
using System.IO;
if (Vm.Recover("set a 1\nadd a 2\nmul a a\nmod a 5\nsnd a\nset a 0\nrcv a\njgz a -1\nset a 1\njgz a -2") != 4) throw new Exception("Recovery test");
if (Vm.Duet("snd 1\nsnd 2\nsnd p\nrcv a\nrcv b\nrcv c\nrcv d") != 3) throw new Exception("Duet test");
Console.WriteLine($"C#: {Vm.Recover(File.ReadAllText("../input.txt"))}");
