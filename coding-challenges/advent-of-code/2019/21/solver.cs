using System;
using System.Collections.Generic;
using System.Linq;

public static class Day
{
    static List<(string, char, char)> Instructions(bool run)
    {
        var code = new List<(string, char, char)>();
        for (int i = 0; i < 3; i++) { code.Add(("NOT", "ABC"[i], i == 0 ? 'J' : 'T')); if (i > 0) code.Add(("OR", 'T', 'J')); }
        code.Add(("AND", 'D', 'J'));
        if (run) code.AddRange(new[] { ("NOT", 'E', 'T'), ("NOT", 'T', 'T'), ("OR", 'H', 'T'), ("AND", 'T', 'J') });
        return code;
    }
    static void Validate(List<(string, char, char)> code, bool run)
    {
        if (code.Count > 15) throw new Exception("Too many spring instructions");
        for (int mask = 0; mask < 512; mask++)
        {
            var r = new Dictionary<char, bool>(); for (int i = 0; i < 9; i++) r["ABCDEFGHI"[i]] = (mask & (1 << i)) != 0;
            r['T'] = r['J'] = false;
            bool expected = r['D'] && !(r['A'] && r['B'] && r['C']) && (!run || r['E'] || r['H']);
            foreach (var (op, s, t) in code) r[t] = op switch { "NOT" => !r[s], "AND" => r[s] && r[t], "OR" => r[s] || r[t], _ => throw new Exception("Invalid operation") };
            if (r['J'] != expected) throw new Exception("Spring truth table failed");
        }
    }
    static string Script(bool run)
    {
        var code = Instructions(run); Validate(code, run);
        return string.Concat(code.Select(i => $"{i.Item1} {i.Item2} {i.Item3}\n")) + (run ? "RUN\n" : "WALK\n");
    }
    public static long Answer(string text, bool part2)
    {
        var output = IntcodeVm.Execute(IntcodeVm.Parse(text), Script(part2).Select(c => (long)c));
        if (output.Length == 0 || output[^1] <= 255) throw new Exception("Springdroid did not report hull damage");
        return output[^1];
    }
    public static void Checks()
    {
        IntcodeVm.SelfTest(); Validate(Instructions(false), false); Validate(Instructions(true), true);
        if (Answer("3,0,1001,0,256,0,4,0,99", false) != 334 || Answer("3,0,1001,0,256,0,4,0,99", true) != 334) throw new Exception("Springdroid self-check failed");
    }
}
