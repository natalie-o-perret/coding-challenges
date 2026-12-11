using System.Diagnostics;

static long Solve(string source, bool part2)
{
    var grid = source.TrimEnd('\r', '\n').Replace("\r", "").Split('\n');
    int h = grid.Length, w = grid[0].Length;
    if (w == 0 || grid.Any(r => r.Length != w)) throw new FormatException("Ragged grid");
    var groups = (from y in Enumerable.Range(0,h) from x in Enumerable.Range(0,w) where grid[y][x] != '.' select (c:grid[y][x],x,y)).GroupBy(p => p.c);
    var found = new HashSet<(int,int)>();
    foreach (var points in groups) foreach (var a in points) foreach (var b in points)
    {
        if (a == b) continue;
        int dx = b.x-a.x, dy = b.y-a.y;
        if (part2)
        {
            int u = Math.Abs(dx), v = Math.Abs(dy);
            while (v != 0) (u,v) = (v,u%v);
            dx /= u; dy /= u;
        }
        int x = part2 ? a.x : a.x-dx, y = part2 ? a.y : a.y-dy;
        while (x >= 0 && x < w && y >= 0 && y < h)
        {
            found.Add((x,y));
            if (!part2) break;
            x -= dx; y -= dy;
        }
    }
    return found.Count;
}

Debug.Assert(Solve("A....\n.....\n..A..\n.....\n....A\n", false) == 2);
Debug.Assert(Solve("A....\n.....\n..A..\n.....\n....A\n", true) == 5);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
