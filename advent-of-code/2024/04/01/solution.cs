using System.Diagnostics;

static long Solve(string source, bool part2)
{
    var grid = source.TrimEnd('\r', '\n').Replace("\r", "").Split('\n');
    int h = grid.Length, w = grid[0].Length;
    if (w == 0 || grid.Any(r => r.Length != w)) throw new FormatException("Ragged grid");
    char At(int x, int y) => x >= 0 && x < w && y >= 0 && y < h ? grid[y][x] : '.';
    bool Pair(char a, char b) => a == 'M' && b == 'S' || a == 'S' && b == 'M';
    long total = 0;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++)
        if (part2)
        {
            if (At(x,y) == 'A' && Pair(At(x-1,y-1),At(x+1,y+1)) && Pair(At(x+1,y-1),At(x-1,y+1))) total++;
        }
        else for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++)
            if ((dx != 0 || dy != 0) && Enumerable.Range(0,4).All(i => At(x+i*dx,y+i*dy) == "XMAS"[i])) total++;
    return total;
}

Debug.Assert(Solve("XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n", false) == 3);
Debug.Assert(Solve("XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n", true) == 1);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
