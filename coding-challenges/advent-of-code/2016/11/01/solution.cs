using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
using System.Text.RegularExpressions;
int Solve(string text, bool extra)
{
    var elements = new Dictionary<string, int[]>();
    var lines = text.Trim().Split('\n');
    if (lines.Length != 4) throw new ArgumentException("Expected four floors");
    var names = new[] { "first", "second", "third", "fourth" };
    for (int floor = 0; floor < 4; floor++)
    {
        if (!lines[floor].StartsWith($"The {names[floor]} floor contains ")) throw new ArgumentException("Invalid floor");
        foreach (Match m in Regex.Matches(lines[floor], @"([a-z]+)(?:-compatible)? (generator|microchip)"))
        {
            string name = m.Groups[1].Value; int k = m.Groups[2].Value == "generator" ? 0 : 1;
            if (!elements.ContainsKey(name)) elements[name] = new[] { -1, -1 };
            if (elements[name][k] != -1) throw new ArgumentException("Duplicate item");
            elements[name][k] = floor;
        }
    }
    if (elements.Count == 0 || elements.Values.Any(p => p.Contains(-1))) throw new ArgumentException("Incomplete pairs");
    var pairs = elements.Values.Select(p => p[0] * 4 + p[1]).ToList();
    if (extra) pairs.AddRange(new[] { 0, 0 });
    int n = pairs.Count;
    if (n > 15) throw new ArgumentException("State exceeds 64-bit encoding");
    bool Safe(int[] ps) { int generators = 0; foreach (int p in ps) generators |= 1 << (p / 4); return ps.All(p => p / 4 == p % 4 || (generators & (1 << (p % 4))) == 0); }
    ulong Key(int e, int[] ps) { Array.Sort(ps); ulong key = (ulong)e; for (int i = 0; i < n; i++) key |= (ulong)ps[i] << (2 + 4 * i); return key; }
    var initial = pairs.ToArray(); if (!Safe(initial)) throw new ArgumentException("Unsafe initial state");
    ulong start = Key(0, initial); var seen = new HashSet<ulong> { start }; var queue = new Queue<(ulong key, int d)>(); queue.Enqueue((start, 0));
    while (queue.TryDequeue(out var state))
    {
        int e = (int)(state.key & 3); var ps = new int[n]; for (int i = 0; i < n; i++) ps[i] = (int)((state.key >> (2 + 4 * i)) & 15);
        if (ps.All(p => p == 15)) return state.d;
        var items = new List<int>(); for (int i = 0; i < n; i++) { if (ps[i] / 4 == e) items.Add(2 * i); if (ps[i] % 4 == e) items.Add(2 * i + 1); }
        foreach (int dest in new[] { e - 1, e + 1 })
        {
            if (dest < 0 || dest > 3 || (dest < e && !ps.Any(p => p / 4 < e || p % 4 < e))) continue;
            for (int a = 0; a < items.Count; a++) for (int b = a; b < items.Count; b++)
            {
                var moved = (int[])ps.Clone();
                int item = items[a]; moved[item / 2] += (dest - e) * (item % 2 == 0 ? 4 : 1);
                if (b != a) { item = items[b]; moved[item / 2] += (dest - e) * (item % 2 == 0 ? 4 : 1); }
                if (Safe(moved)) { ulong key = Key(dest, moved); if (seen.Add(key)) queue.Enqueue((key, state.d + 1)); }
            }
        }
    }
    throw new ArgumentException("No solution");
}
const string sample = "The first floor contains a hydrogen-compatible microchip and a lithium-compatible microchip.\nThe second floor contains a hydrogen generator.\nThe third floor contains a lithium generator.\nThe fourth floor contains nothing relevant.";
if (Solve(sample, false) != 11) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), Path.GetFileName(Environment.CurrentDirectory) == "02")}");
