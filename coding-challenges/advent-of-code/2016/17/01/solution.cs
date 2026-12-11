#:project ../../common/Aoc2016.csproj
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
using Aoc2016;
static string Solve(string code, bool longest)
{
    if (code.Length == 0 || code.Any(c => c > 127 || char.IsWhiteSpace(c))) throw new ArgumentException("Invalid passcode");
    var q = new Queue<(int X, int Y, string Path)>(); q.Enqueue((0, 0, "")); int best = -1;
    var moves = new[] { (0, -1, "U"), (0, 1, "D"), (-1, 0, "L"), (1, 0, "R") };
    while (q.TryDequeue(out var s))
    {
        if (s.X == 3 && s.Y == 3) { if (!longest) return s.Path; best = s.Path.Length; continue; }
        string hash = Hashing.Md5(code + s.Path);
        for (int i = 0; i < 4; i++) { var (dx, dy, c) = moves[i]; int x = s.X + dx, y = s.Y + dy; if (hash[i] >= 'b' && hash[i] <= 'f' && x >= 0 && x < 4 && y >= 0 && y < 4) q.Enqueue((x, y, s.Path + c)); }
    }
    if (best < 0) throw new Exception("No route to vault"); return best.ToString();
}
if (Solve("ihgpwlah", false) != "DDRRRD" || Solve("ihgpwlah", true) != "370") throw new Exception("Assertion failed");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt").Trim(), false));
