using System.Diagnostics;

static long Solve(string source, bool part2)
{
    var grid = source.TrimEnd('\r', '\n').Replace("\r", "").Split('\n');
    int h = grid.Length, w = grid[0].Length;
    if (w == 0 || grid.Any(r => r.Length != w || r.Any(c => !".#^".Contains(c)))) throw new FormatException("Invalid grid");
    var starts = (from y in Enumerable.Range(0,h) from x in Enumerable.Range(0,w) where grid[y][x] == '^' select (x,y)).ToArray();
    if (starts.Length != 1) throw new FormatException("Expected one guard");
    var start = starts[0];
    (bool loop, HashSet<(int,int)> visited) Walk((int,int)? block)
    {
        var (x,y) = start;
        int d = 0;
        var states = new HashSet<(int,int,int)>();
        var visited = new HashSet<(int,int)>();
        (int,int)[] directions = [(0,-1),(1,0),(0,1),(-1,0)];
        while (x >= 0 && x < w && y >= 0 && y < h)
        {
            if (!states.Add((x,y,d))) return (true,visited);
            visited.Add((x,y));
            var (dx,dy) = directions[d];
            int nx = x+dx, ny = y+dy;
            if (block == (nx,ny) || nx >= 0 && nx < w && ny >= 0 && ny < h && grid[ny][nx] == '#') d = (d+1)%4;
            else (x,y) = (nx,ny);
        }
        return (false,visited);
    }
    var baseline = Walk(null);
    if (!part2) return baseline.visited.Count;
    long total = 0;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
        if (grid[y][x] == '.' && (baseline.visited.Contains((x,y)) ? Walk((x,y)).loop : baseline.loop)) total++;
    return total;
}

Debug.Assert(Solve("......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", false) == 8);
Debug.Assert(Solve("......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n", true) == 2);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
