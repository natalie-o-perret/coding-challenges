using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
using System.Text;
string Solve(string text, int size)
{
    string seed = text.Trim();
    if (seed.Length == 0 || seed.Any(c => c != '0' && c != '1') || size <= 0) throw new ArgumentException("Invalid seed or size");
    var lengths = new List<int> { seed.Length };
    while (lengths[^1] < size) lengths.Add(checked(2 * lengths[^1] + 1));
    int Parity(int level, int count)
    {
        if (level == 0) { int p = 0; for (int i = 0; i < count; i++) p ^= seed[i] - '0'; return p; }
        int n = lengths[level - 1];
        if (count <= n) return Parity(level - 1, count);
        int rest = count - n - 1;
        return Parity(level - 1, n - rest) ^ (rest % 2);
    }
    int block = size & -size;
    var answer = new StringBuilder();
    for (int i = 0; i < size; i += block) answer.Append(Parity(lengths.Count - 1, i) ^ Parity(lengths.Count - 1, i + block) ^ (block > 1 ? 1 : 0));
    return answer.ToString();
}
if (Solve("10000", 20) != "01100" || Solve("1", 3) != "100") throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), Path.GetFileName(Environment.CurrentDirectory) == "02" ? 35651584 : 272)}");
