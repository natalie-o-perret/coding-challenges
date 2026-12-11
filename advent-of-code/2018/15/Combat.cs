using System;
using System.Collections.Generic;
using System.Linq;

public static class Combat
{
    static (int Width, string Grid, (int Pos, char Kind)[] Units) Parse(string source)
    {
        var rows = source.Trim().Split('\n').Select(r => r.TrimEnd('\r')).ToArray();
        if (rows.Length < 3 || rows[0].Length < 3)
            throw new ArgumentException("Invalid map");
        int width = rows[0].Length;
        if (rows.Any(r => r.Length != width || r.Any(c => !"#.EG".Contains(c))))
            throw new ArgumentException("Invalid map");
        if (rows[0].Any(c => c != '#') || rows[^1].Any(c => c != '#') || rows.Any(r => r[0] != '#' || r[^1] != '#'))
            throw new ArgumentException("Map must be enclosed");
        string grid = string.Concat(rows);
        var units = Enumerable.Range(0, grid.Length).Where(p => grid[p] == 'E' || grid[p] == 'G').Select(p => (p, grid[p])).ToArray();
        if (units.Length == 0)
            throw new ArgumentException("No units");
        return (width, grid, units);
    }

    public static long? Battle(string source, int power = 3, bool protect = false)
    {
        var (width, grid, units) = Parse(source);
        int[] positions = units.Select(u => u.Pos).ToArray();
        char[] kinds = units.Select(u => u.Kind).ToArray();
        int[] hp = Enumerable.Repeat(200, units.Length).ToArray();
        int[] Neighbours(int p) => [p - width, p - 1, p + 1, p + width];
        var seen = new HashSet<string>();
        for (long rounds = 0; ; rounds++)
        {
            string state = string.Join(",", positions.Zip(hp, (p, h) => $"{p}:{h}"));
            if (!seen.Add(state))
                return null;
            foreach (int i in Enumerable.Range(0, hp.Length).OrderBy(i => positions[i]).ToArray())
            {
                if (hp[i] <= 0)
                    continue;
                int[] enemies = Enumerable.Range(0, hp.Length).Where(j => hp[j] > 0 && kinds[j] != kinds[i]).ToArray();
                if (enemies.Length == 0)
                    return checked(rounds * hp.Sum(h => (long)Math.Max(0, h)));
                int[] Adjacent() => enemies.Where(j => Neighbours(positions[i]).Contains(positions[j])).ToArray();
                if (Adjacent().Length == 0)
                {
                    var occupied = Enumerable.Range(0, hp.Length).Where(j => j != i && hp[j] > 0).Select(j => positions[j]).ToHashSet();
                    var targets = enemies.SelectMany(j => Neighbours(positions[j])).Where(p => grid[p] != '#' && !occupied.Contains(p)).ToHashSet();
                    int[] distance = Enumerable.Repeat(-1, grid.Length).ToArray();
                    int[] first = new int[grid.Length];
                    var queue = new Queue<int>();
                    queue.Enqueue(positions[i]);
                    distance[positions[i]] = 0;
                    while (queue.TryDequeue(out int p))
                        foreach (int n in Neighbours(p))
                            if (grid[n] != '#' && !occupied.Contains(n) && distance[n] < 0)
                            {
                                distance[n] = distance[p] + 1;
                                first[n] = distance[p] == 0 ? n : first[p];
                                queue.Enqueue(n);
                            }
                    int target = targets.Where(p => distance[p] >= 0).OrderBy(p => distance[p]).ThenBy(p => p).DefaultIfEmpty(-1).First();
                    if (target >= 0)
                        positions[i] = first[target];
                }
                int victim = Adjacent().OrderBy(j => hp[j]).ThenBy(j => positions[j]).DefaultIfEmpty(-1).First();
                if (victim >= 0)
                {
                    hp[victim] -= kinds[i] == 'E' ? power : 3;
                    if (protect && kinds[victim] == 'E' && hp[victim] <= 0)
                        return null;
                }
            }
        }
    }

    public static long Solve(string source, bool part2 = false)
    {
        if (!part2)
            return Battle(source) ?? throw new InvalidOperationException("Stalemate");
        if (!Parse(source).Units.Any(u => u.Kind == 'E'))
            throw new ArgumentException("No elves");
        // Above 200 every elf attack already kills in one hit.
        for (int power = 3; power <= 200; power++)
            if (Battle(source, power, true) is long answer)
                return answer;
        throw new InvalidOperationException("No casualty-free elf victory (stalemate or unavoidable death)");
    }

    public static void Check()
    {
        const string sample = "#######\n#.G...#\n#...EG#\n#.#.#G#\n#..G#E#\n#.....#\n#######";
        if (Solve(sample) != 27730 || Solve(sample, true) != 4988 || Solve("#####\n#EG.#\n#####") != 134 || Solve("#####\n#EG.#\n#####", true) != 134 || Battle("#####\n#E#G#\n#####") != null)
            throw new Exception("Assertion failed");
    }
}
