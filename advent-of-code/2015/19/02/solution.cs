using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

static string[] Atoms(string text)
{
    var tokens = Regex.Matches(text, "[A-Z][a-z]?|e").Select(m => m.Value).ToArray();
    if (tokens.Length == 0 || string.Concat(tokens) != text)
        throw new ArgumentException("Invalid molecule");
    return tokens;
}

static ((string Left, string Right)[] Rules, string Target) Parse(string text)
{
    var sections = text.Trim().Replace("\r\n", "\n").Split("\n\n");
    if (sections.Length != 2 || !Regex.IsMatch(sections[1], @"\A[A-Za-z0-9]+\z"))
        throw new ArgumentException("Expected rules, a blank line, and one molecule");
    var rules = sections[0]
        .Split('\n')
        .Select(line =>
        {
            var sides = line.Split(" => ");
            if (sides.Length != 2 || sides.Any(s => !Regex.IsMatch(s, @"\A[A-Za-z0-9]+\z")))
                throw new ArgumentException("Invalid replacement rule");
            return (sides[0], sides[1]);
        })
        .ToArray();
    return (rules, sections[1]);
}

static IEnumerable<string[]> Replacements(string[] word, string[] left, string[] right)
{
    for (int i = 0; i + left.Length <= word.Length; i++)
        if (word.AsSpan(i, left.Length).SequenceEqual(left))
            yield return word[..i].Concat(right).Concat(word[(i + left.Length)..]).ToArray();
}

static int? ReverseSearch((string Left, string Right)[] rules, string target)
{
    if (rules.Any(r => r.Right.Length < r.Left.Length))
        throw new ArgumentException("Raw-string search requires nonshrinking rules");
    int shrink = Math.Max(1, rules.Max(r => r.Right.Length - r.Left.Length));
    int Heuristic(string word) => (word.Length - 1 + shrink - 1) / shrink;
    var queue = new PriorityQueue<(string Word, int Cost), int>();
    var best = new Dictionary<string, int> { [target] = 0 };
    queue.Enqueue((target, 0), Heuristic(target));
    while (queue.TryDequeue(out var state, out _))
    {
        var (word, cost) = state;
        if (best[word] != cost)
            continue;
        if (word == "e")
            return cost;
        foreach (var (left, right) in rules)
            for (int i = 0; i + right.Length <= word.Length; i++)
            {
                if (!word.AsSpan(i, right.Length).SequenceEqual(right))
                    continue;
                string key = word[..i] + left + word[(i + right.Length)..];
                if (!best.TryGetValue(key, out int old) || cost + 1 < old)
                {
                    best[key] = cost + 1;
                    queue.Enqueue((key, cost + 1), cost + 1 + Heuristic(key));
                }
            }
    }
    return null;
}

static void Relax(Dictionary<int, int> costs, int symbol, int cost)
{
    if (!costs.TryGetValue(symbol, out int old) || cost < old)
        costs[symbol] = cost;
}

static int? ChartMinimum((string[] Left, string[] Right)[] rules, string[] target)
{
    var ids = rules
        .SelectMany(r => r.Left.Concat(r.Right))
        .Concat(target)
        .Append("e")
        .Distinct()
        .Select((s, i) => (s, i))
        .ToDictionary(x => x.s, x => x.i);
    int size = ids.Count;
    var units = new Dictionary<int, List<int>>();
    var binary = new Dictionary<int, List<(int Parent, int Sibling, int Weight)>>();
    void AddBinary(int child, int parent, int sibling, int weight)
    {
        if (!binary.ContainsKey(child))
            binary[child] = new();
        binary[child].Add((parent, sibling, weight));
    }
    foreach (var (left, right) in rules)
    {
        int parent = ids[left[0]];
        int[] children = right.Select(s => ids[s]).ToArray();
        if (children.Length == 1)
        {
            if (!units.ContainsKey(children[0]))
                units[children[0]] = new();
            units[children[0]].Add(parent);
        }
        else
        {
            for (int i = 0; i < children.Length - 2; i++)
            {
                AddBinary(children[i], parent, size, i == 0 ? 1 : 0);
                parent = size++;
            }
            AddBinary(children[^2], parent, children[^1], children.Length == 2 ? 1 : 0);
        }
    }
    // Breadth-first unit closure handles cycles. One binarised edge costs a rewrite.
    var ancestors = new Dictionary<int, int>[size];
    for (int child = 0; child < size; child++)
    {
        var costs = new Dictionary<int, int> { [child] = 0 };
        var queue = new Queue<int>();
        queue.Enqueue(child);
        while (queue.TryDequeue(out int current))
            if (units.TryGetValue(current, out var parents))
                foreach (int parent in parents)
                    if (costs.TryAdd(parent, costs[current] + 1))
                        queue.Enqueue(parent);
        ancestors[child] = costs;
    }
    int n = target.Length;
    var chart = new Dictionary<int, int>[n, n + 1];
    for (int length = 1; length <= n; length++)
    for (int start = 0; start + length <= n; start++)
    {
        int end = start + length;
        var cell = new Dictionary<int, int>();
        if (length == 1)
            cell[ids[target[start]]] = 0;
        for (int split = start + 1; split < end; split++)
            foreach (var (child, cost) in chart[start, split])
                if (binary.TryGetValue(child, out var productions))
                    foreach (var (parent, sibling, weight) in productions)
                        if (chart[split, end].TryGetValue(sibling, out int other))
                            Relax(cell, parent, cost + other + weight);
        foreach (var (child, cost) in cell.ToArray())
        foreach (var (parent, weight) in ancestors[child])
            Relax(cell, parent, cost + weight);
        chart[start, end] = cell;
    }
    return chart[0, n].TryGetValue(ids["e"], out int answer) ? answer : null;
}

static void Check(bool condition)
{
    if (!condition)
        throw new Exception("Self-check failed");
}
static int Solve(string text)
{
    var (rules, target) = Parse(text);
    (string[] Left, string[] Right)[] tokenRules = [];
    string[] tokenTarget = [];
    bool safe = false;
    try
    {
        tokenRules = rules.Select(r => (Atoms(r.Left), Atoms(r.Right))).ToArray();
        tokenTarget = Atoms(target);
        var symbols = tokenRules.SelectMany(r => r.Right).Concat(tokenTarget).Distinct().ToArray();
        // A two-letter LHS can also straddle X + e.
        bool crosses = rules.Any(r =>
            r.Left.Length == 2
            && r.Left.EndsWith('e')
            && symbols.Contains(r.Left[..1])
            && symbols.Contains("e")
        );
        safe =
            !crosses
            && tokenRules.All(r => r.Left.Length == 1)
            && rules.All(r =>
                symbols.All(atom =>
                    !atom.Contains(r.Left, StringComparison.Ordinal) || atom == r.Left
                )
            );
    }
    catch (ArgumentException) { }
    int? answer = safe ? ChartMinimum(tokenRules, tokenTarget) : ReverseSearch(rules, target);
    return answer ?? throw new ArgumentException("Molecule cannot be derived from e");
}

string sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n";
Check(Solve(sample + "HOH") == 3 && Solve(sample + "HOHOHO") == 6);
Check(Solve("e => AB\nAB => ABA\n\nABA") == 2);
Check(Solve("e => ABCD\n\nABCD") == 1);
Check(Solve("e => He\nH => HO\n\nHOe") == 2);
Check(Solve("e => H2O\nH => OO\n\nOO2O") == 2);
Check(Solve("e => BH\nB => H\nH => e\nHe => ZZ\n\nZZ") == 4);
var choices = new[] { ("e", "A"), ("e", "B"), ("A", "AA"), ("A", "B"), ("B", "AB"), ("B", "A") }
    .Select(r => (Left: Atoms(r.Item1), Right: Atoms(r.Item2)))
    .ToArray();

// Every subset, including unit cycles and unreachable words, checked against BFS.
for (int mask = 0; mask < 64; mask++)
{
    var rules = choices.Where((r, i) => (mask & (1 << i)) != 0).ToArray();
    var distances = new Dictionary<string, int> { ["e"] = 0 };
    var queue = new Queue<string[]>();
    queue.Enqueue(["e"]);
    while (queue.TryDequeue(out var word))
        foreach (var (left, right) in rules)
        foreach (var next in Replacements(word, left, right))
            if (
                next.Length <= 3
                && distances.TryAdd(string.Join(" ", next), distances[string.Join(" ", word)] + 1)
            )
                queue.Enqueue(next);
    for (int length = 1; length <= 3; length++)
    for (int bits = 0; bits < (1 << length); bits++)
    {
        var word = Enumerable
            .Range(0, length)
            .Select(i => ((bits >> i) & 1) == 0 ? "A" : "B")
            .ToArray();
        int? expected = distances.TryGetValue(string.Join(" ", word), out int cost) ? cost : null;
        Check(ChartMinimum(rules, word) == expected);
    }
}
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
