using System;
using System.Collections.Generic;
using System.Linq;

public static class Solver
{
    public static string Solve(string source, int part)
    {
        var sections = source.Replace("\r\n", "\n").Trim().Split("\n\n");
        if (sections.Length != 2) throw new FormatException("Expected rules and messages");
        var rules = new Dictionary<int, (char Terminal, int[][] Branches)>();
        int Number(string s) { if (s.Length == 0 || !s.All(char.IsAsciiDigit)) throw new FormatException("Invalid rule number"); return int.Parse(s); }
        foreach (var line in sections[0].Split('\n'))
        {
            var pair = line.Split(": ");
            if (pair.Length != 2) throw new FormatException("Invalid rule");
            int id = Number(pair[0]); string body = pair[1];
            if (body == "\"a\"" || body == "\"b\"") rules.Add(id, (body[1], []));
            else
            {
                var branches = body.Split(" | ").Select(b => b.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(Number).ToArray()).ToArray();
                if (branches.Any(b => b.Length == 0)) throw new FormatException("Empty rule");
                rules.Add(id, ('\0', branches));
            }
        }
        if (!rules.ContainsKey(0) || rules.Values.Any(r => r.Branches.Any(b => b.Any(n => !rules.ContainsKey(n))))) throw new FormatException("Undefined rule");
        if (part == 2)
        {
            if (rules.ContainsKey(8)) { if (!rules.ContainsKey(42)) throw new FormatException("Missing rule 42"); rules[8] = ('\0', [[42], [42, 8]]); }
            if (rules.ContainsKey(11)) { if (!rules.ContainsKey(42) || !rules.ContainsKey(31)) throw new FormatException("Missing recursive dependency"); rules[11] = ('\0', [[42, 31], [42, 11, 31]]); }
        }
        int answer = 0;
        foreach (var message in sections[1].Split('\n'))
        {
            if (message.Length == 0 || message.Any(c => c != 'a' && c != 'b')) throw new FormatException("Invalid message");
            var chart = new Dictionary<(int, int), HashSet<int>>();
            foreach (int id in rules.Keys) for (int start = 0; start <= message.Length; start++) chart[(id, start)] = [];
            bool changed;
            do
            {
                changed = false;
                foreach (var (id, rule) in rules) for (int start = 0; start < message.Length; start++)
                {
                    var ends = new HashSet<int>();
                    if (rule.Terminal != '\0') { if (message[start] == rule.Terminal) ends.Add(start + 1); }
                    else foreach (var branch in rule.Branches)
                    {
                        var positions = new HashSet<int> { start };
                        foreach (int child in branch) positions = positions.SelectMany(p => chart[(child, p)]).ToHashSet();
                        ends.UnionWith(positions);
                    }
                    foreach (int end in ends) changed |= chart[(id, start)].Add(end);
                }
            } while (changed);
            if (chart[(0, 0)].Contains(message.Length)) answer++;
        }
        return answer.ToString();
    }
    public static void Check()
    {
        if (Solve("0: 1\n1: 1 2 | 2\n2: \"a\"\n\na\naa\naaa\nb", 1) != "3") throw new Exception("Left recursion failed");
        string text = "0: 8 11\n8: 42\n11: 42 31\n42: \"a\"\n31: \"b\"\n\naab\naaab\naaaabb\nab";
        if (Solve(text, 1) != "1" || Solve(text, 2) != "3") throw new Exception("Recursive rules failed");
    }
}
