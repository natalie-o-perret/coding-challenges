using System;
using System.Collections.Generic;
using System.Linq;

public static class Day
{
    static IEnumerable<int> Neighbours(int p, int w, int length)
    {
        int x = p % w, y = p / w;
        foreach (var (nx, ny) in new[] { (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1) }) if (nx >= 0 && nx < w && ny >= 0 && ny < length / w) yield return ny * w + nx;
    }
    static bool Upper(char c) => c >= 'A' && c <= 'Z';
    static (char[], int, int[], int[], bool[]) Parse(string text)
    {
        var rows = text.TrimEnd('\r', '\n').Replace("\r", "").Split('\n');
        if (rows.Length == 0 || rows.Any(r => r.Any(c => c != ' ' && c != '#' && c != '.' && !Upper(c)))) throw new ArgumentException("Invalid portal maze");
        int w = rows.Max(r => r.Length) + 2;
        var grid = (new string(' ', w) + string.Concat(rows.Select(r => " " + r.PadRight(w - 2) + " ")) + new string(' ', w)).ToCharArray();
        var exterior = new HashSet<int> { 0 }; var q = new Queue<int>(); q.Enqueue(0);
        while (q.TryDequeue(out int p)) foreach (int next in Neighbours(p, w, grid.Length)) if (grid[next] == ' ' && exterior.Add(next)) q.Enqueue(next);
        var groups = new Dictionary<string, List<(int, bool)>>(); var used = new HashSet<int>();
        for (int p = 0; p < grid.Length; p++) if (grid[p] == '.')
        {
            int x = p % w, y = p / w;
            foreach (var (dx, dy) in new[] { (1, 0), (-1, 0), (0, 1), (0, -1) })
            {
                int ax = x + dx, ay = y + dy, bx = x + 2 * dx, by = y + 2 * dy;
                if (ax < 0 || ax >= w || bx < 0 || bx >= w || ay < 0 || ay >= grid.Length / w || by < 0 || by >= grid.Length / w) continue;
                int a = ay * w + ax, b = by * w + bx;
                if (!Upper(grid[a]) || !Upper(grid[b])) continue;
                string label = dx + dy > 0 ? new string(new[] { grid[a], grid[b] }) : new string(new[] { grid[b], grid[a] });
                int nx = x + 3 * dx, ny = y + 3 * dy;
                bool outer = nx < 0 || nx >= w || ny < 0 || ny >= grid.Length / w || exterior.Contains(ny * w + nx);
                if (!groups.ContainsKey(label)) groups[label] = new();
                groups[label].Add((p, outer)); used.Add(a); used.Add(b);
            }
        }
        if (Enumerable.Range(0, grid.Length).Any(i => Upper(grid[i]) && !used.Contains(i))) throw new ArgumentException("Unattached portal label");
        foreach (string label in new[] { "AA", "ZZ" }) if (!groups.TryGetValue(label, out var entries) || entries.Count != 1 || !entries[0].Item2) throw new ArgumentException("Invalid terminal portal");
        var positions = new List<int> { groups["AA"][0].Item1, groups["ZZ"][0].Item1 }; var mates = new List<int> { 0, 1 }; var inner = new List<bool> { false, false };
        foreach (var (label, entries) in groups) if (label != "AA" && label != "ZZ")
        {
            if (entries.Count != 2 || entries[0].Item2 == entries[1].Item2) throw new ArgumentException("Portal needs inner and outer entrances");
            int i = positions.Count;
            foreach (var (p, outer) in entries) { positions.Add(p); inner.Add(!outer); }
            mates.Add(i + 1); mates.Add(i);
        }
        if (positions.Distinct().Count() != positions.Count) throw new ArgumentException("Overlapping entrances");
        return (grid, w, positions.ToArray(), mates.ToArray(), inner.ToArray());
    }
    static int[,] Corridors(char[] grid, int w, int[] positions, bool positive)
    {
        int n = positions.Length; var result = new int[n, n];
        var indexes = positions.Select((p, i) => (p, i)).ToDictionary(p => p.p, p => p.i);
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++) result[i, j] = i == j ? 0 : -1;
            if (positive && i < 2) continue;
            var queue = new Queue<(int, int)>(); var seen = new HashSet<int> { positions[i] }; queue.Enqueue((positions[i], 0));
            while (queue.TryDequeue(out var node))
            {
                var (p, d) = node; if (indexes.TryGetValue(p, out int j)) result[i, j] = d;
                if (p != positions[i] && indexes.ContainsKey(p)) continue;
                foreach (int next in Neighbours(p, w, grid.Length)) if (grid[next] == '.' && !(positive && (next == positions[0] || next == positions[1])) && seen.Add(next)) queue.Enqueue((next, d + 1));
            }
        }
        return result;
    }
    static bool Improve(int[,] d, int i, int j, int value)
    {
        if (value >= 0 && (d[i, j] < 0 || value < d[i, j])) { d[i, j] = value; return true; }
        return false;
    }
    static void Close(int[,] d)
    {
        int n = d.GetLength(0);
        for (int k = 0; k < n; k++) for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) if (d[i, k] >= 0 && d[k, j] >= 0) Improve(d, i, j, checked(d[i, k] + d[k, j]));
    }
    static int Recursive(int[,] root, int[,] positive, int[] mates, bool[] inner)
    {
        int n = mates.Length; bool changed = true;
        for (int i = 2; i < n; i++) if (!inner[i]) for (int j = 0; j < n; j++) if (i != j) root[i, j] = root[j, i] = -1;
        while (changed)
        {
            Close(positive); changed = false;
            for (int i = 2; i < n; i++) if (inner[i]) for (int j = 2; j < n; j++) if (!inner[j] && positive[mates[i], j] >= 0) changed = Improve(positive, i, mates[j], checked(positive[mates[i], j] + 2)) || changed;
        }
        for (int i = 2; i < n; i++) if (inner[i]) for (int j = 2; j < n; j++) if (!inner[j] && positive[mates[i], j] >= 0) Improve(root, i, mates[j], checked(positive[mates[i], j] + 2));
        Close(root); return root[0, 1];
    }
    public static int Answer(string text, bool part2)
    {
        var (grid, w, positions, mates, inner) = Parse(text); var root = Corridors(grid, w, positions, false);
        if (part2) return Recursive(root, Corridors(grid, w, positions, true), mates, inner);
        for (int i = 2; i < mates.Length; i++) Improve(root, i, mates[i], 1);
        Close(root); return root[0, 1];
    }
    const string Sample = "         A\n         A\n  #######.#########\n  #######.........#\n  #######.#######.#\n  #######.#######.#\n  #######.#######.#\n  #####  B    ###.#\nBC...##  C    ###.#\n  ##.##       ###.#\n  ##...DE  F  ###.#\n  #####    G  ###.#\n  #########.#####.#\nDE..#######...###.#\n  #.#########.###.#\nFG..#########.....#\n  ###########.#####\n             Z\n             Z";
    public static void Checks()
    {
        if (Answer(Sample, false) != 23 || Answer(Sample, true) != 26) throw new Exception("Portal sample failed");
        var root = new int[10, 10]; for (int i = 0; i < 10; i++) for (int j = 0; j < 10; j++) root[i, j] = i == j ? 0 : -1;
        foreach (var (i, j) in new[] { (0, 2), (3, 4), (5, 7), (6, 9), (8, 1) }) root[i, j] = root[j, i] = 1;
        var positive = (int[,])root.Clone(); for (int i = 0; i < 10; i++) for (int j = 0; j < 10; j++) if (i != j && (i < 2 || j < 2)) positive[i, j] = -1;
        if (Recursive(root, positive, new[] { 0, 1, 3, 2, 5, 4, 7, 6, 9, 8 }, new[] { false, false, true, false, true, false, true, false, true, false }) != 9) throw new Exception("Nested portal self-check failed");
        var blocked = new int[4, 4]; var isolated = new int[4, 4];
        for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) blocked[i, j] = isolated[i, j] = i == j ? 0 : -1;
        blocked[0, 2] = blocked[2, 1] = 1;
        if (Recursive(blocked, isolated, new[] { 0, 1, 3, 2 }, new[] { false, false, false, true }) != -1) throw new Exception("Outer portal must be a wall at level zero");
    }
}
