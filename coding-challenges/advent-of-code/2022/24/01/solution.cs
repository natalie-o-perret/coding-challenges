#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day24.Solve("#.######\n#>>.<^<#\n#.<..<<#\n#>v.><>#\n#<^v^^>#\n######.#", 1) == 18);
Console.WriteLine($"C#: {Day24.Solve(File.ReadAllText("../input.txt"), 1)}");
