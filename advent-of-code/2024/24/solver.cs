using System;
using System.Collections.Generic;
using System.Linq;
using System.Numerics;

public static class CrossedWires
{
    public record Gate(string A, string Op, string B, string Out);

    public static (Dictionary<string, int>, Gate[]) Parse(string source)
    {
        var sections = source.Replace("\r", "").Trim().Split("\n\n");
        if (sections.Length != 2) throw new FormatException("expected inputs and gates");
        var values = new Dictionary<string, int>();
        foreach (var line in sections[0].Split('\n'))
        {
            var fields = line.Split(": ");
            if (fields.Length != 2 || fields[1] is not ("0" or "1")) throw new FormatException("invalid bit");
            values.Add(fields[0], int.Parse(fields[1]));
        }
        var names = values.Keys.ToHashSet();
        var gates = sections[1].Split('\n').Select(line =>
        {
            var f = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
            if (f.Length != 5 || f[3] != "->" || f[1] is not ("AND" or "OR" or "XOR")) throw new FormatException("invalid gate");
            if (!names.Add(f[4])) throw new FormatException("duplicate output");
            return new Gate(f[0], f[1], f[2], f[4]);
        }).ToArray();
        if (gates.Any(g => !names.Contains(g.A) || !names.Contains(g.B))) throw new FormatException("undefined wire");
        return (values, gates);
    }

    public static BigInteger Evaluate(Dictionary<string, int> initial, Gate[] gates)
    {
        var values = new Dictionary<string, int>(initial);
        var pending = gates.ToList();
        while (pending.Count > 0)
        {
            var rest = new List<Gate>();
            foreach (var g in pending)
            {
                if (!values.TryGetValue(g.A, out var a) || !values.TryGetValue(g.B, out var b)) { rest.Add(g); continue; }
                values[g.Out] = g.Op switch { "AND" => a & b, "OR" => a | b, "XOR" => a ^ b, _ => throw new FormatException() };
            }
            if (rest.Count == pending.Count) throw new InvalidOperationException("cyclic circuit");
            pending = rest;
        }
        BigInteger answer = 0;
        var bits = new HashSet<int>();
        foreach (var (name, value) in values.Where(v => v.Key.StartsWith('z')))
        {
            var bit = int.Parse(name[1..]);
            if (bit < 0 || !bits.Add(bit)) throw new FormatException("invalid output bit");
            answer |= (BigInteger)value << bit;
        }
        if (!bits.SetEquals(Enumerable.Range(0, bits.Count))) throw new FormatException("non-contiguous output");
        return answer;
    }

    public static string Repair(Dictionary<string, int> values, Gate[] gates, int pairCount = 4)
    {
        var xs = values.Keys.Where(k => k.StartsWith('x')).Order().ToArray();
        var ys = values.Keys.Where(k => k.StartsWith('y')).Order().ToArray();
        if (xs.Length == 0 || xs.Length != ys.Length) throw new FormatException("missing adder inputs");
        string Wire(char prefix, int bit) => prefix + bit.ToString().PadLeft(xs[0].Length - 1, '0');
        int n = xs.Length;
        if (!xs.SequenceEqual(Enumerable.Range(0, n).Select(i => Wire('x', i))) || !ys.SequenceEqual(Enumerable.Range(0, n).Select(i => Wire('y', i)))) throw new FormatException("non-contiguous inputs");
        (string, string, string) Key(string op, string a, string b) => string.CompareOrdinal(a, b) <= 0 ? (op, a, b) : (op, b, a);
        var index = new Dictionary<(string, string, string), int>();
        for (int i = 0; i < gates.Length; i++) index.Add(Key(gates[i].Op, gates[i].A, gates[i].B), i);
        int Find(string op, string a, string b) => index.GetValueOrDefault(Key(op, a, b), -1);
        var basic = Enumerable.Range(0, n).Select(i => (P: Find("XOR", xs[i], ys[i]), G: Find("AND", xs[i], ys[i]))).ToArray();
        if (basic.Any(x => x.P < 0 || x.G < 0)) throw new FormatException("missing input gates");
        var original = gates.Select(g => g.Out).ToArray();
        if (!original.Where(w => w.StartsWith('z')).ToHashSet().SetEquals(Enumerable.Range(0, n + 1).Select(i => Wire('z', i)))) throw new FormatException("invalid adder outputs");
        var seen = new HashSet<string>();

        List<(string, string)> Search(string[] outputs, HashSet<string> used, List<(string, string)> swaps)
        {
            if (!seen.Add(string.Join('|', outputs) + ":" + string.Join('|', used.Order()))) return null;
            var producers = outputs.Select((name, i) => (name, i)).ToDictionary(x => x.name, x => x.i);
            List<(string, string)> Apply(params (int Producer, string Target)[] requirements)
            {
                var trial = (string[])outputs.Clone();
                var touched = new HashSet<string>(used);
                var pairs = new List<(string, string)>(swaps);
                foreach (var (producer, target) in requirements)
                {
                    var current = trial[producer];
                    if (current == target) continue;
                    if (touched.Contains(current) || touched.Contains(target) || !producers.ContainsKey(target)) return null;
                    int other = Array.IndexOf(trial, target);
                    (trial[producer], trial[other]) = (target, current);
                    touched.Add(current); touched.Add(target);
                    pairs.Add((current, target));
                    if (pairs.Count > pairCount) return null;
                }
                return trial.SequenceEqual(outputs) ? null : Search(trial, touched, pairs);
            }
            var alternatives = new List<(string Op, int A, int B, bool Paired)>();
            List<(string, string)> Backtrack(params (int, string)[] requirements)
            {
                var result = requirements.Length > 0 ? Apply(requirements) : null;
                if (result != null) return result;
                foreach (var (op, a, b, paired) in alternatives.AsEnumerable().Reverse())
                    foreach (var g in gates.Where(g => g.Op == op && producers.ContainsKey(g.A) && producers.ContainsKey(g.B) && (!paired || Find("AND", g.A, g.B) >= 0)))
                        foreach (var (u, v) in new[] { (g.A, g.B), (g.B, g.A) })
                        {
                            result = Apply((a, u), (b, v));
                            if (result != null) return result;
                        }
                return null;
            }
            var (p0, carry0) = basic[0];
            int carry = carry0;
            if (outputs[p0] != Wire('z', 0)) return Apply((p0, Wire('z', 0)));
            for (int bit = 1; bit < n; bit++)
            {
                var (p, g) = basic[bit];
                alternatives.Add(("XOR", p, carry, true));
                int s = Find("XOR", outputs[p], outputs[carry]), h = Find("AND", outputs[p], outputs[carry]);
                if (s < 0 || h < 0) return Backtrack();
                if (outputs[s] != Wire('z', bit)) return Backtrack((s, Wire('z', bit)));
                alternatives.Add(("OR", g, h, false));
                int next = Find("OR", outputs[g], outputs[h]);
                if (next < 0) return Backtrack();
                carry = next;
            }
            if (outputs[carry] != Wire('z', n)) return Backtrack((carry, Wire('z', n)));
            // Every sum and carry matches the ripple recurrence, proving all input combinations.
            return swaps.Count == pairCount ? swaps : Backtrack();
        }
        var solution = Search(original, new(), new()) ?? throw new InvalidOperationException("no disjoint ripple-adder repair");
        return string.Join(',', solution.SelectMany(p => new[] { p.Item1, p.Item2 }).Order());
    }

    public static void SelfTest()
    {
        var values = new Dictionary<string, int>();
        for (int i = 0; i < 4; i++) { values[$"x{i:00}"] = (5 >> i) & 1; values[$"y{i:00}"] = (6 >> i) & 1; }
        var gates = new List<Gate> { new("x00", "XOR", "y00", "z00"), new("x00", "AND", "y00", "c01") };
        for (int i = 1; i < 4; i++)
        {
            string x = $"x{i:00}", y = $"y{i:00}", p = $"p{i:00}", g = $"g{i:00}", h = $"h{i:00}", c = $"c{i:00}";
            gates.AddRange([new(x, "XOR", y, p), new(x, "AND", y, g), new(p, "XOR", c, $"z{i:00}"), new(p, "AND", c, h), new(g, "OR", h, i == 3 ? "z04" : $"c{i + 1:00}")]);
        }
        if (Evaluate(values, gates.ToArray()) != 11 || Repair(values, gates.ToArray(), 0) != "") throw new Exception("adder test");
        var swaps = new Dictionary<string, string>();
        foreach (var (a, b) in new[] { ("z00", "z01"), ("z02", "z03"), ("p01", "g01"), ("p02", "g02") }) { swaps[a] = b; swaps[b] = a; }
        var broken = gates.Select(g => g with { Out = swaps.GetValueOrDefault(g.Out, g.Out) }).ToArray();
        if (Repair(values, broken) != "g01,g02,p01,p02,z00,z01,z02,z03") throw new Exception("repair test");
        for (int x = 0; x < 16; x++) for (int y = 0; y < 16; y++)
        {
            for (int i = 0; i < 4; i++) { values[$"x{i:00}"] = (x >> i) & 1; values[$"y{i:00}"] = (y >> i) & 1; }
            if (Evaluate(values, gates.ToArray()) != x + y) throw new Exception("whole-adder test");
        }
    }
}
