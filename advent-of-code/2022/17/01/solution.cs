#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
foreach (string jets in new[] { "<", ">", "<>", "><<>", "<<>><>" })
    System.Diagnostics.Debug.Assert(Day17.Height(jets, 500, true, 1) == Day17.Height(jets, 500, false));
System.Diagnostics.Debug.Assert(Day17.Height("<", 1000, false) == 2200);
System.Diagnostics.Debug.Assert(Day17.Height(">", 1000, false) == 2600);
System.Diagnostics.Debug.Assert(Day17.Solve(">>><<><>><<<>><>>><<<>>><<<><<<>><>><<>>", 1) == 3068);
Console.WriteLine($"C#: {Day17.Solve(File.ReadAllText("../input.txt"), 1)}");
