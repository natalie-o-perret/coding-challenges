using System.Numerics;
using System.Text.RegularExpressions;

public static class Device
{
    static readonly string[] Ops = "addr addi mulr muli banr bani borr bori setr seti gtir gtri gtrr eqir eqri eqrr".Split(' ');
    readonly record struct Ins(int O, long A, long B, int C);
    static bool Ra(int o) => o is >= 0 and <= 8 or 11 or 12 or 14 or 15;
    static bool Rb(int o) => o is 0 or 2 or 4 or 6 or 10 or 12 or 13 or 15;
    static void Require(bool b) { if (!b) throw new ArgumentException("Invalid device input"); }
    static bool Apply(Ins v, long[] r)
    {
        bool Valid(long x) => x >= 0 && x < r.Length;
        if (v.O < 0 || v.O > 15 || !Valid(v.C) || Ra(v.O) && !Valid(v.A) || Rb(v.O) && !Valid(v.B)) return false;
        long x = Ra(v.O) ? r[v.A] : v.A, y = Rb(v.O) ? r[v.B] : v.B;
        r[v.C] = v.O switch { < 2 => checked(x + y), < 4 => checked(x * y), < 6 => x & y, < 8 => x | y, < 10 => x, < 13 => x > y ? 1 : 0, _ => x == y ? 1 : 0 };
        return true;
    }
    static long[] Nums(string s)
    {
        string pattern = s.StartsWith("Before:") || s.StartsWith("After:") ? @"^(?:Before|After):\s*\[\s*-?\d+\s*,\s*-?\d+\s*,\s*-?\d+\s*,\s*-?\d+\s*\]$" : @"^\s*-?\d+\s+-?\d+\s+-?\d+\s+-?\d+\s*$";
        Require(Regex.IsMatch(s, pattern));
        return Regex.Matches(s, @"-?\d+").Select(m => long.Parse(m.Value)).ToArray();
    }
    static int[] Mapping(int[] masks)
    {
        List<int[]> answers = []; int[] a = Enumerable.Repeat(-1, 16).ToArray();
        void Search(int used)
        {
            if (answers.Count > 1) return;
            var todo = Enumerable.Range(0, 16).Where(i => a[i] < 0).OrderBy(i => BitOperations.PopCount((uint)(masks[i] & ~used))).ToArray();
            if (todo.Length == 0) { answers.Add((int[])a.Clone()); return; }
            int i = todo[0];
            for (int op = 0; op < 16; op++) if ((masks[i] & (1 << op)) != 0 && (used & (1 << op)) == 0) { a[i] = op; Search(used | (1 << op)); a[i] = -1; }
        }
        Search(0); Require(answers.Count == 1); return answers[0];
    }
    static long Day16(string source, int part)
    {
        var lines = source.Split('\n').Select(s => s.Trim()).Where(s => s.Length > 0).ToArray();
        int[] masks = Enumerable.Repeat(65535, 16).ToArray(); List<Ins> program = []; long count = 0;
        for (int i = 0; i < lines.Length;)
        {
            if (lines[i].StartsWith("Before:"))
            {
                Require(i + 2 < lines.Length && !lines[i + 1].Contains(':'));
                Require(i + 2 < lines.Length && lines[i + 2].StartsWith("After:"));
                var before = Nums(lines[i]); var v = Nums(lines[i + 1]); var after = Nums(lines[i + 2]);
                Require(before.Length == 4 && after.Length == 4 && v.Length == 4 && v[0] is >= 0 and < 16 && v[3] is >= 0 and < 4);
                int mask = 0;
                for (int op = 0; op < 16; op++) { var r = (long[])before.Clone(); if (Apply(new(op, v[1], v[2], checked((int)v[3])), r) && r.SequenceEqual(after)) mask |= 1 << op; }
                if (BitOperations.PopCount((uint)mask) >= 3) count++;
                masks[v[0]] &= mask; i += 3;
            }
            else { Require(!lines[i].Contains(':')); var v = Nums(lines[i++]); Require(v.Length == 4 && v[0] is >= 0 and < 16 && v[3] is >= 0 and < 4); program.Add(new((int)v[0], v[1], v[2], checked((int)v[3]))); }
        }
        if (part == 1) return count;
        var table = Mapping(masks); long[] registers = new long[4];
        foreach (var v in program) Require(Apply(v with { O = table[v.O] }, registers));
        return registers[0];
    }
    static (int, Ins[]) Parse(string source)
    {
        var lines = source.Split('\n').Where(s => !string.IsNullOrWhiteSpace(s)).Select(s => s.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries)).ToArray();
        Require(lines.Length > 0 && lines[0].Length == 2 && lines[0][0] == "#ip");
        int ip = int.Parse(lines[0][1]); Require(ip is >= 0 and < 6);
        return (ip, lines.Skip(1).Select(w => { Require(w.Length == 4); var v = new Ins(Array.IndexOf(Ops, w[0]), long.Parse(w[1]), long.Parse(w[2]), int.Parse(w[3])); Require(Apply(v, new long[6])); return v; }).ToArray());
    }
    static bool Distinct(params long[] v) => v.All(x => x is >= 0 and < 6) && v.Distinct().Count() == v.Length;
    static bool Block(Ins[] p, int pc, Ins[] e) => p.Skip(pc).Take(e.Length).Select(v => v.O is 8 or 9 ? v with { B = 0 } : v).SequenceEqual(e);
    static long? Accelerate(Ins[] p, int pc, int ip, long[] r)
    {
        if (pc + 15 <= p.Length)
        {
            long nb = p[pc + 3].B;
            int x = p[pc].C, y = p[pc + 1].C, t = p[pc + 2].C, n = nb is >= 0 and < 6 ? (int)nb : -1, a = p[pc + 6].C;
            Ins[] e = [new(9, 1, 0, x), new(9, 1, 0, y), new(2, x, y, t), new(15, t, n, t), new(0, t, ip, ip), new(1, ip, 1, ip), new(0, x, a, a), new(1, y, 1, y), new(12, y, n, t), new(0, ip, t, ip), new(9, pc + 1, 0, ip), new(1, x, 1, x), new(12, x, n, t), new(0, t, ip, ip), new(9, pc, 0, ip)];
            if (Distinct(ip, x, y, t, n, a) && Block(p, pc, e) && r[n] > 0)
            {
                long target = r[n];
                for (long d = 1; d <= target / d; d++) if (target % d == 0) { r[a] = checked(r[a] + d); if (d != target / d) r[a] = checked(r[a] + target / d); }
                r[x] = r[y] = checked(target + 1); r[t] = 1; r[ip] = pc + 14; return pc + 15;
            }
        }
        if (pc + 11 <= p.Length)
        {
            long nb = p[pc + 3].B;
            int q = p[pc].C, t = p[pc + 1].C, n = nb is >= 0 and < 6 ? (int)nb : -1;
            Ins[] e = [new(9, 0, 0, q), new(1, q, 1, t), new(3, t, 256, t), new(12, t, n, t), new(0, t, ip, ip), new(1, ip, 1, ip), new(9, pc + 8, 0, ip), new(1, q, 1, q), new(9, pc, 0, ip), new(8, q, 0, n), new(9, p[pc + 10].A, 0, ip)];
            if (Distinct(ip, q, t, n) && Block(p, pc, e) && r[n] >= 0 && r[n] <= long.MaxValue - 256) { r[q] = r[n] / 256; r[t] = 1; r[n] = r[q]; r[ip] = p[pc + 10].A; return checked(r[ip] + 1); }
        }
        return null;
    }
    static long Day19(string source, int part)
    {
        var (ip, p) = Parse(source); long[] r = new long[6]; r[0] = part - 1;
        for (long pc = 0; pc >= 0 && pc < p.Length;) { r[ip] = pc; if (Accelerate(p, (int)pc, ip, r) is long next) pc = next; else { Require(Apply(p[pc], r)); pc = checked(r[ip] + 1); } }
        return r[0];
    }
    static long Day21(string source, int part)
    {
        var (ip, p) = Parse(source); Require(ip != 0);
        var watches = Enumerable.Range(0, p.Length).Where(i => p[i].O == 15 && (p[i].A == 0) != (p[i].B == 0)).ToArray(); Require(watches.Length == 1);
        int watch = watches[0], flag = p[watch].C, other = checked((int)(p[watch].A == 0 ? p[watch].B : p[watch].A));
        Require(watch + 1 < p.Length && flag != 0 && flag != ip && (p[watch + 1] == new Ins(0, flag, ip, ip) || p[watch + 1] == new Ins(0, ip, flag, ip)));
        HashSet<long> exits = [];
        for (long pc = watch + 3; pc >= 0 && pc < p.Length;) { var v = p[pc]; Require(exits.Add(pc) && v.O == 9 && v.C == ip); pc = checked(v.A + 1); }
        for (int j = 0; j < p.Length; j++) { var v = p[j]; Require(v.C != 0 && (j == watch || !(Ra(v.O) && v.A == 0 || Rb(v.O) && v.B == 0))); }
        long[] r = new long[6]; HashSet<string> states = []; HashSet<long> values = []; long? last = null;
        for (long pc = 0; pc >= 0 && pc < p.Length;)
        {
            r[ip] = pc;
            if (pc == watch) { if (!states.Add(string.Join(",", r))) return last ?? throw new ArgumentException("No nonnegative halting value"); if (r[other] >= 0 && values.Add(r[other]) && (last is null || part == 2)) last = r[other]; r[flag] = 0; pc++; }
            else if (Accelerate(p, (int)pc, ip, r) is long next) pc = next;
            else { Require(Apply(p[pc], r)); pc = checked(r[ip] + 1); }
        }
        throw new ArgumentException("False continuation must reach a repeating checkpoint state");
    }
    public static long Solve(string source, int day, int part) => day switch { 16 => Day16(source, part), 19 => Day19(source, part), 21 => Day21(source, part), _ => throw new ArgumentException("day") };
    public static void SelfTest()
    {
        string divisor = "#ip 5\nseti 6 0 4\nseti 1 0 1\nseti 1 0 2\nmulr 1 2 3\neqrr 3 4 3\naddr 3 5 5\naddi 5 1 5\naddr 1 0 0\naddi 2 1 2\ngtrr 2 4 3\naddr 5 3 5\nseti 2 0 5\naddi 1 1 1\ngtrr 1 4 3\naddr 3 5 5\nseti 1 0 5\naddi 0 1000 0\nseti 99 0 5";
        Require(Day19(divisor, 2) == 1013);
        string division = "#ip 5\nseti 1000000000000 0 1\nseti 0 0 2\naddi 2 1 3\nmuli 3 256 3\ngtrr 3 1 3\naddr 3 5 5\naddi 5 1 5\nseti 9 0 5\naddi 2 1 2\nseti 1 0 5\nsetr 2 0 1\nseti 11 0 5\neqrr 1 0 3\naddr 3 5 5\nseti 0 0 5";
        Require(Day21(division, 1) == 3906250000 && Day21(division, 2) == 0);
        Require(Day16("Before: [3, 2, 1, 1]\n9 2 1 2\nAfter: [3, 2, 2, 1]", 1) == 1);
        Require(Mapping(Enumerable.Range(0, 16).Select(i => i == 1 ? 3 : 1 << i).ToArray()).SequenceEqual(Enumerable.Range(0, 16)));
        Require(Day19("#ip 5\naddi 0 7 0\nseti 99 0 5", 2) == 8);
        string s = "#ip 5\naddi 1 1 1\nbani 1 3 1\neqrr 1 0 2\naddr 2 5 5\nseti -1 0 5";
        Require(Day21(s, 1) == 1 && Day21(s, 2) == 0);
        string duplicate = "#ip 5\nseti 0 0 2\nseti 1 0 1\ngtri 2 1 3\naddr 1 3 1\neqrr 1 0 3\naddr 3 5 5\nseti 7 0 5\nseti 99 0 5\naddi 2 1 2\ngtri 2 2 3\naddr 3 5 5\nseti 0 0 5\nseti 0 0 2\nseti 0 0 5";
        Require(Day21(duplicate, 1) == 1 && Day21(duplicate, 2) == 2);
    }
}
