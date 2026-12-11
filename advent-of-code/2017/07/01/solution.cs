#:property CheckForOverflowUnderflow=true
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
static void Require(bool condition) { if (!condition) throw new Exception("invalid input or failed assertion"); }
static string[] Words(string s) => s.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
static string Solve(string source, int part)
{
    var nodes = new Dictionary<string, (long Weight, string[] Children)>(); var parents = new Dictionary<string, string>(); foreach (var line in source.Trim().Split('\n')) { var f = Words(line.Replace("(", "").Replace(")", "").Replace(",", "")); Require(f.Length >= 2 && (f.Length == 2 || f[2] == "->")); nodes.Add(f[0], (long.Parse(f[1]), f.Length > 2 ? f[3..] : [])); }
    foreach (var (name, node) in nodes) foreach (var c in node.Children) { Require(nodes.ContainsKey(c)); parents.Add(c, name); }
    var roots = nodes.Keys.Where(n => !parents.ContainsKey(n)).ToArray(); Require(roots.Length == 1); var root = roots[0]; var totals = new Dictionary<string, long>(); var visiting = new HashSet<string>(); long Total(string name) { Require(visiting.Add(name)); var n = nodes[name]; long sum = n.Weight + n.Children.Sum(Total); visiting.Remove(name); totals.Add(name, sum); return sum; }
    Total(root); Require(totals.Count == nodes.Count); if (part == 1) return root;
    long? Balanced(string name, string changed, long delta) { var n = nodes[name]; var sub = n.Children.Select(c => Balanced(c, changed, delta)).ToArray(); if (sub.Any(v => v is null) || sub.Distinct().Count() > 1) return null; return n.Weight + (name == changed ? delta : 0) + sub.Sum(v => v!.Value); }
    var answers = new List<long>(); foreach (var (name, node) in nodes) { var branch = name; while (parents.TryGetValue(branch, out var parent)) { var sibling = nodes[parent].Children.FirstOrDefault(c => c != branch); if (sibling != null) { long delta = totals[sibling] - totals[branch]; if (delta != 0 && Balanced(root, name, delta) != null) answers.Add(node.Weight + delta); break; } branch = parent; } }
    Require(answers.Count == 1); return answers[0].ToString();
}
Require(Solve("root (1) -> left, right\nleft (1) -> a, b, c\na (2)\nb (2)\nc (3)\nright (7)", 1) == "root");
Require(Solve("pbga (66)\nxhth (57)\nebii (61)\nhavc (66)\nktlj (57)\nfwft (72) -> ktlj, cntj, xhth\nqoyq (66)\npadx (45) -> pbga, havc, qoyq\ntknk (41) -> ugml, padx, fwft\njptl (61)\nugml (68) -> gyxo, ebii, jptl\ngyxo (61)\ncntj (57)", 1) == "tknk");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 1));
