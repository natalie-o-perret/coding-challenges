using System.Text.RegularExpressions;
namespace AoC2022;

public static class Day22
{
    readonly record struct V(int X, int Y, int Z) { public static V operator -(V v) => new(-v.X, -v.Y, -v.Z); }
    readonly record struct Face(V R, V D, V N);
    public static int Solve(string input, int part)
    {
        var halves = input.Replace("\r", "").TrimEnd().Split("\n\n");
        var originalRows = halves[0].Split('\n');
        int offsetX = originalRows.Where(r => r.Any(c => c != ' ')).Min(r => r.TakeWhile(c => c == ' ').Count());
        var rows = originalRows.Select(r => r.Length <= offsetX ? "" : r[offsetX..]).ToArray(); int h = rows.Length, w = rows.Max(r => r.Length);
        char Cell(int x, int y) => y >= 0 && y < h && x >= 0 && x < rows[y].Length ? rows[y][x] : ' ';
        if (rows.Any(r => r.Any(c => c != ' ' && c != '.' && c != '#'))) throw new FormatException();
        int size = (int)Math.Sqrt(rows.Sum(r => r.Count(c => c != ' ')) / 6);
        var faces = new Dictionary<(int x, int y), Face>();
        int x = rows[0].IndexOf('.'), y = 0, dir = 0;
        (int dx, int dy)[] directions = [(1, 0), (0, 1), (-1, 0), (0, -1)];
        if (x < 0) throw new FormatException();
        if (part == 2)
        {
            if (size == 0 || rows.Sum(r => r.Count(c => c != ' ')) != 6 * size * size) throw new FormatException("Invalid cube area");
            var q = new Queue<(int x, int y)>(); var start = (x / size, 0); faces[start] = new(new(1, 0, 0), new(0, 1, 0), new(0, 0, 1)); q.Enqueue(start);
            while (q.TryDequeue(out var p))
            {
                var f = faces[p];
                for (int d = 0; d < 4; d++)
                {
                    var step = directions[d]; var next = (x: p.x + step.dx, y: p.y + step.dy);
                    if (Cell(next.x * size, next.y * size) == ' ') continue;
                    var folded = d switch { 0 => new Face(-f.N, f.D, f.R), 1 => new Face(f.R, -f.N, f.D), 2 => new Face(f.N, f.D, -f.R), _ => new Face(f.R, f.N, -f.D) };
                    if (faces.TryGetValue(next, out var existing)) { if (existing != folded) throw new FormatException("Inconsistent net"); }
                    else { faces[next] = folded; q.Enqueue(next); }
                }
            }
            if (faces.Count != 6 || faces.Values.Select(f => f.N).Distinct().Count() != 6) throw new FormatException("Invalid net");
            foreach (var p in faces.Keys) for (int b = 0; b < size; b++) for (int a = 0; a < size; a++) if (Cell(p.x * size + a, p.y * size + b) == ' ') throw new FormatException("Incomplete face");
        }
        string path = halves[1].Trim();
        var tokens = Regex.Matches(path, @"\d+|[LR]");
        if (string.Concat(tokens.Select(m => m.Value)) != path) throw new FormatException();
        foreach (Match token in tokens)
        {
            if (token.Value == "L") { dir = (dir + 3) % 4; continue; }
            if (token.Value == "R") { dir = (dir + 1) % 4; continue; }
            for (int i = 0; i < int.Parse(token.Value); i++)
            {
                int nx = x + directions[dir].dx, ny = y + directions[dir].dy, nd = dir;
                if (Cell(nx, ny) == ' ')
                {
                    if (part == 1)
                    {
                        nx = (nx + w) % w; ny = (ny + h) % h;
                        while (Cell(nx, ny) == ' ') { nx = (nx + directions[dir].dx + w) % w; ny = (ny + directions[dir].dy + h) % h; }
                    }
                    else
                    {
                        var f = faces[(x / size, y / size)];
                        V normal = dir switch { 0 => f.R, 1 => f.D, 2 => -f.R, _ => -f.D };
                        var destination = faces.Single(p => p.Value.N == normal); var g = destination.Value;
                        V travel = -f.N;
                        nd = travel == g.R ? 0 : travel == g.D ? 1 : travel == -g.R ? 2 : travel == -g.D ? 3 : throw new FormatException();
                        int offset = dir % 2 == 0 ? y % size : x % size;
                        V edge = dir % 2 == 0 ? f.D : f.R, targetEdge = nd % 2 == 0 ? g.D : g.R;
                        if (edge == -targetEdge) offset = size - 1 - offset;
                        else if (edge != targetEdge) throw new FormatException();
                        nx = destination.Key.x * size + (nd == 0 ? 0 : nd == 2 ? size - 1 : offset);
                        ny = destination.Key.y * size + (nd == 1 ? 0 : nd == 3 ? size - 1 : offset);
                    }
                }
                if (Cell(nx, ny) == '#') break;
                if (Cell(nx, ny) != '.') throw new FormatException();
                x = nx; y = ny; dir = nd;
            }
        }
        return 1000 * (y + 1) + 4 * (x + offsetX + 1) + dir;
    }
}
