using System.Text.RegularExpressions;
public static class Solver
{
    public static int[]? Run(int[] p, ulong a, ulong b, ulong c, int cap)
    {
        int ip = 0; var output = new List<int>(); var seen = new HashSet<(int, ulong, ulong, ulong)>();
        while (ip < p.Length)
        {
            if (!seen.Add((ip, a, b, c))) return null; if (ip + 1 >= p.Length) throw new FormatException("Truncated instruction"); int op = p[ip], v = p[ip + 1], next = ip + 2; if (new[] { 0, 2, 5, 6, 7 }.Contains(op) && v == 7) throw new FormatException("Invalid combo"); ulong combo = v switch { < 4 => (ulong)v, 4 => a, 5 => b, 6 => c, _ => 0 }; ulong divided = combo >= 64 ? 0 : a >> (int)combo;
            switch (op) { case 0: a = divided; break; case 1: b ^= (ulong)v; break; case 2: b = combo % 8; break; case 3: if (a != 0) next = v; break; case 4: b ^= c; break; case 5: output.Add((int)(combo % 8)); if (output.Count > cap) return null; break; case 6: b = divided; break; case 7: c = divided; break; default: throw new FormatException("Invalid opcode"); }
            ip = next;
        }
        return output.ToArray();
    }
    public static int LoopShift(int[] p)
    {
        if (p.Length < 2 || p[^2] != 3 || p[^1] != 0) return 0; bool b = false, c = false; int shifts = 0, shift = 0, outputs = 0;
        for (int i = 0; i < p.Length - 2; i += 2)
        {
            int op = p[i], v = p[i + 1]; if (op == 3 || (new[] { 0, 2, 5, 6, 7 }.Contains(op) && ((v == 5 && !b) || (v == 6 && !c))) || (op == 1 && !b) || (op == 4 && !(b && c))) return 0;
            if (op == 0) { if (v < 1 || v > 3) return 0; shifts++; shift = v; }
            if (new[] { 1, 2, 4, 6 }.Contains(op)) b = true; if (op == 7) c = true; if (op == 5) outputs++;
        }
        return shifts == 1 && outputs == 1 ? shift : 0;
    }
    public static ulong Quine(int[] p, ulong b, ulong c)
    {
        int shift = LoopShift(p); ulong answer = 1;
        if (shift > 0)
        {
            // A loses shift bits and B/C have no incoming reads, so upper chunks reproduce suffixes.
            var candidates = new List<ulong> { 0 }; for (int i = p.Length - 1; i >= 0; i--) { var next = new List<ulong>(); foreach (ulong high in candidates) { if (high > ulong.MaxValue >> shift) continue; for (ulong low = 0; low < 1UL << shift; low++) { ulong a = high << shift | low; if (Run(p, a, b, c, p.Length - i) is { } output && output.SequenceEqual(p[i..])) next.Add(a); } } if (next.Count == 0) throw new Exception("No quine within uint64"); candidates = next; }
            answer = candidates.Min();
        }
        else
        {
            // shortcut: unusual loops use exhaustive search, add symbolic execution if needed for speed.
            while (!(Run(p, answer, b, c, p.Length) is { } output && output.SequenceEqual(p))) answer = checked(answer + 1);
        }
        if (!(Run(p, answer, b, c, p.Length) is { } verified && verified.SequenceEqual(p))) throw new Exception("Verification failed"); return answer;
    }
    public static string Solve(string text, int part)
    {
        var m = Regex.Match(text, @"\ARegister A: (\d+)\s+Register B: (\d+)\s+Register C: (\d+)\s+Program: ([0-7](?:,[0-7])*)\s*\z"); if (!m.Success) throw new FormatException("Invalid VM input"); ulong a = ulong.Parse(m.Groups[1].Value), b = ulong.Parse(m.Groups[2].Value), c = ulong.Parse(m.Groups[3].Value); var p = m.Groups[4].Value.Split(',').Select(int.Parse).ToArray(); if (p.Length % 2 != 0 || Enumerable.Range(0, p.Length / 2).Any(i => new[] { 0, 2, 5, 6, 7 }.Contains(p[2 * i]) && p[2 * i + 1] == 7)) throw new FormatException("Invalid instruction");
        return part == 2 ? Quine(p, b, c).ToString() : string.Join(',', Run(p, a, b, c, int.MaxValue) ?? throw new Exception("Non-terminating program"));
    }
}
