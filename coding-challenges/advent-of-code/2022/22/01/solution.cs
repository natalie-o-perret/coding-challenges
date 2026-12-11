#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day22.Solve("...\n\n4", 1) == 1008);
System.Diagnostics.Debug.Assert(Day22.Solve("   ..\n   ..\n ......\n ......\n   ..\n   ..\n   ..\n   ..\n\n8R8L", 1) == 1016);
Console.WriteLine($"C#: {Day22.Solve(File.ReadAllText("../input.txt"), 1)}");
