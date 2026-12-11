#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day22.Solve("   ..\n   ..\n ......\n ......\n   ..\n   ..\n   ..\n   ..\n\n8R8L", 2) == 1016);
System.Diagnostics.Debug.Assert(Day22.Solve("        ...#\n        .#..\n        #...\n        ....\n...#.......#\n........#...\n..#....#....\n..........#.\n        ...#....\n        .....#..\n        .#......\n        ......#.\n\n10R5L5R10L4R5L5", 2) == 5031);
Console.WriteLine($"C#: {Day22.Solve(File.ReadAllText("../input.txt"), 2)}");
