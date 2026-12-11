using System;
using System.Collections.Generic;

public static class Solver
{
    static readonly Dictionary<string, (int X, int Y)> Directions = new() { ["e"] = (1, 0), ["w"] = (-1, 0), ["ne"] = (1, -1), ["nw"] = (0, -1), ["se"] = (0, 1), ["sw"] = (-1, 1) };
    static int Tiles(string source, int days)
    {
        source = source.Replace("\r\n", "\n").TrimEnd('\n'); if (source.Length == 0 || days < 0) throw new FormatException("Expected paths");
        var black = new HashSet<(int, int)>();
        foreach (string line in source.Split('\n'))
        {
            if (line.Length == 0) throw new FormatException("Empty path"); int x = 0, y = 0;
            for (int i = 0; i < line.Length;)
            {
                int width = line[i] == 'e' || line[i] == 'w' ? 1 : 2;
                if (i + width > line.Length || !Directions.TryGetValue(line.Substring(i, width), out var d)) throw new FormatException("Invalid direction");
                x = checked(x + d.X); y = checked(y + d.Y); i += width;
            }
            if (!black.Add((x, y))) black.Remove((x, y));
        }
        for (int day = 0; day < days; day++)
        {
            var counts = new Dictionary<(int, int), int>();
            foreach (var (x, y) in black) foreach (var (dx, dy) in Directions.Values) { var tile = (checked(x + dx), checked(y + dy)); counts[tile] = counts.GetValueOrDefault(tile) + 1; }
            var next = new HashSet<(int, int)>(); foreach (var (tile, n) in counts) if (n == 2 || n == 1 && black.Contains(tile)) next.Add(tile); black = next;
        }
        return black.Count;
    }
    public static string Solve(string source, int part) => Tiles(source, part == 2 ? 100 : 0).ToString();
    public static void Check() { if (Tiles("esew\nnwwswee", 0) != 2 || Tiles("e\ne", 0) != 0 || Tiles("e\nw", 1) != 1 || Tiles("e", 1) != 0) throw new Exception("Self-check failed"); }
}
