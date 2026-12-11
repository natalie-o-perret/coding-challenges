using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
using System.Text.RegularExpressions;
(int compare, Dictionary<int, long> outputs) Solve(string text, long wantLow, long wantHigh)
{
    var rules = new Dictionary<int, ((string kind, int id) low, (string kind, int id) high)>();
    var bots = new Dictionary<int, List<long>>(); var outputs = new Dictionary<int, long>();
    var ready = new Queue<int>(); int compare = -1;
    void Give(string kind, int id, long value)
    {
        if (kind == "output") { outputs.Add(id, value); return; }
        if (!bots.ContainsKey(id)) bots[id] = new();
        bots[id].Add(value); if (bots[id].Count == 2) ready.Enqueue(id);
    }
    var initial = new List<(int, long)>();
    foreach (var line in text.Trim().Split('\n'))
    {
        var m = Regex.Match(line.Trim(), @"^value (\d+) goes to bot (\d+)$");
        if (m.Success) { initial.Add((int.Parse(m.Groups[2].Value), long.Parse(m.Groups[1].Value))); continue; }
        m = Regex.Match(line.Trim(), @"^bot (\d+) gives low to (bot|output) (\d+) and high to (bot|output) (\d+)$");
        if (!m.Success) throw new ArgumentException("Invalid bot instruction");
        rules.Add(int.Parse(m.Groups[1].Value), ((m.Groups[2].Value, int.Parse(m.Groups[3].Value)), (m.Groups[4].Value, int.Parse(m.Groups[5].Value))));
    }
    foreach (var (id, value) in initial) Give("bot", id, value);
    while (ready.TryDequeue(out int id))
    {
        if (bots[id].Count != 2) throw new ArgumentException("Bot capacity exceeded");
        long low = bots[id].Min(), high = bots[id].Max(); bots[id].Clear();
        if (low == wantLow && high == wantHigh) compare = id;
        var (lo, hi) = rules[id]; Give(lo.kind, lo.id, low); Give(hi.kind, hi.id, high);
    }
    return (compare, outputs);
}
const string sample = "value 5 goes to bot 2\nbot 2 gives low to bot 1 and high to bot 0\nvalue 3 goes to bot 1\nbot 1 gives low to output 1 and high to bot 0\nbot 0 gives low to output 2 and high to output 0\nvalue 2 goes to bot 2";
var check = Solve(sample, 2, 5);
if (check.compare != 2 || check.outputs[0] * check.outputs[1] * check.outputs[2] != 30) throw new Exception("Assertion failed");
var answer = Solve(File.ReadAllText("../input.txt"), 17, 61);
bool part2 = Path.GetFileName(Environment.CurrentDirectory) == "02";
if (!part2 && answer.compare < 0) throw new ArgumentException("No matching comparison");
Console.WriteLine($"C#: {(part2 ? checked(answer.outputs[0] * answer.outputs[1] * answer.outputs[2]) : answer.compare)}");
