using System;
using System.Linq;
using System.Collections.Generic;
public static class Puzzle
{
    public static long Solve(string source, int minutes)
    {
        if (minutes < 0) throw new ArgumentOutOfRangeException(nameof(minutes));
        var rows = source.Trim().Split('\n').Select(r => r.TrimEnd('\r')).ToArray();
        int w = rows[0].Length, h = rows.Length;
        if (w == 0 || rows.Any(r => r.Length != w || r.Any(c => !".|#".Contains(c)))) throw new FormatException("Invalid grid");
        string state = string.Concat(rows); var seen = new Dictionary<string, int>(); int t = 0;
        while (t < minutes)
        {
            if (seen.TryGetValue(state, out int old)) { int skip = (minutes - t) / (t - old); if (skip > 0) { t += skip * (t - old); continue; } }
            seen[state] = t;
            var next = new char[w * h];
            for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
            {
                int trees = 0, yards = 0;
                for (int ny = Math.Max(0, y - 1); ny <= Math.Min(h - 1, y + 1); ny++) for (int nx = Math.Max(0, x - 1); nx <= Math.Min(w - 1, x + 1); nx++) if (nx != x || ny != y)
                {
                    if (state[ny * w + nx] == '|') trees++; if (state[ny * w + nx] == '#') yards++;
                }
                char c = state[y * w + x]; next[y * w + x] = c == '.' && trees >= 3 ? '|' : c == '|' && yards >= 3 ? '#' : c == '#' && (trees == 0 || yards == 0) ? '.' : c;
            }
            state = new string(next); t++;
        }
        return (long)state.Count(c => c == '|') * state.Count(c => c == '#');
    }
    public static void Check()
    {
        string cycle = "#....|..|.|.\n..|.#.#||...\n..#|.|..|#|#\n#..##|||.#|.\n...|#|||#...\n|||#||##|#..\n#....|.||###\n|||||||##.#|\n.#|.|.#.|###\n.|.|.#.|#...\n....|.||..||\n.|##.#||.|||";
        if (Solve(cycle, 10) != 160 || Solve(cycle, 1000000000) != 360) throw new Exception("Cycle self-check failed");
        if (Solve(".#.#...|#.\n.....#|##|\n.|..|...#.\n..|#.....#\n#.#|||#|#|\n...#.||...\n.|....|...\n||...#|.#|\n|.||||..|.\n...#.|..|.", 10) != 1147 || Solve(".|\n#.", 1000000000) != 0) throw new Exception("Self-check failed");
        if (Solve(new string('|', 50000) + new string('#', 50000), 0) != 2500000000L) throw new Exception("Resource product overflow");
    }
}
