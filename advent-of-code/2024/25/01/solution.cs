using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

static long Solve(string source)
{
    var locks = new List<int[]>();
    var keys = new List<int[]>();
    foreach (var block in source.Replace("\r", "").Trim().Split("\n\n"))
    {
        var rows = block.Split('\n');
        if (rows.Length != 7 || rows.Any(r => r.Length != 5 || r.Any(c => c is not ('#' or '.')))) throw new FormatException("invalid schematic");
        bool isLock = rows[0] == "#####" && rows[6] == ".....";
        bool isKey = rows[0] == "....." && rows[6] == "#####";
        if (!isLock && !isKey) throw new FormatException("invalid boundary");
        var profile = new int[5];
        for (int x = 0; x < 5; x++)
        {
            bool gap = false;
            for (int y = 0; y < 7; y++)
            {
                char cell = rows[isLock ? y : 6 - y][x];
                if (cell == '.') gap = true;
                else { if (gap) throw new FormatException("non-contiguous column"); profile[x]++; }
            }
            profile[x]--;
        }
        (isLock ? locks : keys).Add(profile);
    }
    return locks.Sum(l => (long)keys.Count(k => Enumerable.Range(0, 5).All(i => l[i] + k[i] <= 5)));
}

if (Solve("#####\n.....\n.....\n.....\n.....\n.....\n.....\n\n.....\n.....\n.....\n.....\n.....\n.....\n#####") != 1) throw new Exception("fit test");
if (Solve("#####\n#####\n#####\n#####\n#####\n#####\n.....\n\n.....\n.....\n.....\n.....\n.....\n#####\n#####") != 0) throw new Exception("collision test");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
