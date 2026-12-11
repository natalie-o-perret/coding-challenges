#:project ../../common/Aoc2016.csproj
using System;
using System.IO;
using Aoc2016;
int Solve(string salt, int rounds, int needed)
{
    salt = salt.Trim();
    if (salt.Length == 0 || rounds < 1 || needed < 1) throw new ArgumentException("Invalid parameters");
    (int triple, int mask) Digest(int index)
    {
        var value = salt + index;
        for (int r = 0; r < rounds; r++) value = Hashing.Md5(value);
        int triple = -1, mask = 0;
        for (int i = 0; i + 2 < value.Length; i++)
        {
            if (value[i] != value[i + 1] || value[i] != value[i + 2]) continue;
            int c = "0123456789abcdef".IndexOf(value[i]);
            if (triple == -1) triple = c;
            if (i + 4 < value.Length && value[i] == value[i + 3] && value[i] == value[i + 4]) mask |= 1 << c;
        }
        return (triple, mask);
    }
    var window = new (int triple, int mask)[1001];
    var counts = new int[16];
    void Add(int mask, int delta) { for (int c = 0; c < 16; c++) if ((mask & (1 << c)) != 0) counts[c] += delta; }
    for (int i = 0; i <= 1000; i++) { window[i] = Digest(i); if (i > 0) Add(window[i].mask, 1); }
    int found = 0;
    for (int i = 0; ; i++)
    {
        var current = window[i % 1001];
        if (current.triple >= 0 && counts[current.triple] > 0 && ++found == needed) return i;
        Add(window[(i + 1) % 1001].mask, -1);
        window[i % 1001] = Digest(i + 1001);
        Add(window[i % 1001].mask, 1);
    }
}
if (Solve("abc", 1, 1) != 39 || Solve("abc", 2017, 1) != 10) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), Path.GetFileName(Environment.CurrentDirectory) == "02" ? 2017 : 1, 64)}");
