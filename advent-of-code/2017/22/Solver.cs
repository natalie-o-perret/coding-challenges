using System;
using System.Collections.Generic;
public static class Solver
{
    public static int Infect(string source, int bursts, bool evolved)
    {
        var rows = source.Replace("\r", "").TrimEnd('\n').Split('\n');
        if (rows.Length % 2 == 0) throw new FormatException("Expected odd square grid");
        var nodes = new Dictionary<(int, int), byte>(); int center = rows.Length / 2;
        for (int y = 0; y < rows.Length; y++)
        {
            if (rows[y].Length != rows.Length) throw new FormatException("Expected square grid");
            for (int x = 0; x < rows.Length; x++)
            {
                if (rows[y][x] == '#') nodes[(x - center, y - center)] = 2;
                else if (rows[y][x] != '.') throw new FormatException("Invalid node");
            }
        }
        var moves = new[] { (0, -1), (1, 0), (0, 1), (-1, 0) };
        int px = 0, py = 0, direction = 0, answer = 0;
        for (int i = 0; i < bursts; i++)
        {
            var key = (px, py); nodes.TryGetValue(key, out byte state);
            direction = (direction + (evolved ? state - 1 : state == 2 ? 1 : -1) + 4) % 4;
            byte next = (byte)((state + (evolved ? 1 : 2)) % 4);
            if (next == 0) nodes.Remove(key); else nodes[key] = next;
            if (next == 2) answer++;
            var (dx, dy) = moves[direction]; px += dx; py += dy;
        }
        return answer;
    }
}
