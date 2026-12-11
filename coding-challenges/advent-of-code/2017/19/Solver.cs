using System;
using System.Collections.Generic;
using System.Text;
public static class Solver
{
    public static (string Letters, int Steps) Trace(string source)
    {
        var grid = source.Replace("\r", "").TrimEnd('\n').Split('\n');
        if (grid.Length == 0 || grid[0].IndexOf('|') < 0 || grid[0].IndexOf('|') != grid[0].LastIndexOf('|')) throw new FormatException("Expected one entrance");
        char At(int a, int b) => b >= 0 && b < grid.Length && a >= 0 && a < grid[b].Length ? grid[b][a] : ' ';
        int x = grid[0].IndexOf('|'), y = 0, dx = 0, dy = 1, steps = 0;
        var letters = new StringBuilder();
        var seen = new HashSet<(int, int, int, int)>();
        while (At(x, y) != ' ')
        {
            if (!seen.Add((x, y, dx, dy))) throw new FormatException("Cyclic path");
            char cell = At(x, y);
            if (char.IsAsciiLetter(cell)) letters.Append(cell);
            else if (cell == '+')
            {
                var turns = new List<(int, int)>();
                foreach (var (a, b) in new[] { (dy, dx), (-dy, -dx) }) if (At(x + a, y + b) != ' ') turns.Add((a, b));
                if (turns.Count != 1) throw new FormatException("Ambiguous junction");
                (dx, dy) = turns[0];
            }
            else if (cell != '|' && cell != '-') throw new FormatException("Invalid path cell");
            x += dx; y += dy; steps++;
        }
        return (letters.ToString(), steps);
    }
}
