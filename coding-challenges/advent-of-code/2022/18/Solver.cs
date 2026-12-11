namespace AoC2022;

public static class Day18
{
    public static int Solve(string input, int part)
    {
        var cubes = input.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(l => { var n = l.Split(',').Select(int.Parse).ToArray(); if (n.Length != 3) throw new FormatException(); return (x: n[0], y: n[1], z: n[2]); }).ToHashSet();
        (int x, int y, int z)[] Neighbors((int x, int y, int z) p) => [(p.x + 1, p.y, p.z), (p.x - 1, p.y, p.z), (p.x, p.y + 1, p.z), (p.x, p.y - 1, p.z), (p.x, p.y, p.z + 1), (p.x, p.y, p.z - 1)];
        if (part == 1) return cubes.Sum(p => Neighbors(p).Count(n => !cubes.Contains(n)));
        int ax = cubes.Min(p => p.x) - 1, bx = cubes.Max(p => p.x) + 1, ay = cubes.Min(p => p.y) - 1, by = cubes.Max(p => p.y) + 1, az = cubes.Min(p => p.z) - 1, bz = cubes.Max(p => p.z) + 1;
        var air = new HashSet<(int, int, int)> { (ax, ay, az) }; var q = new Queue<(int, int, int)>(); q.Enqueue((ax, ay, az)); int area = 0;
        while (q.TryDequeue(out var p)) foreach (var n in Neighbors(p))
            if (cubes.Contains(n)) area++;
            else if (n.x >= ax && n.x <= bx && n.y >= ay && n.y <= by && n.z >= az && n.z <= bz && air.Add(n)) q.Enqueue(n);
        return area;
    }
}
