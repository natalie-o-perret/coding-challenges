using System;
using System.IO;
using System.Linq;
static string Rotate(string s, int n) { n = (n % s.Length + s.Length) % s.Length; return s[(s.Length - n)..] + s[..(s.Length - n)]; }
static string Apply(string s, string line, bool inverse)
{
    var t = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
    int Index(string v) { int i = int.Parse(v); if (i < 0 || i >= s.Length) throw new ArgumentException("Index out of bounds"); return i; }
    switch (t)
    {
        case ["swap", "position", var a, "with", "position", var b]: { int x = Index(a), y = Index(b); var c = s.ToCharArray(); (c[x], c[y]) = (c[y], c[x]); return new string(c); }
        case ["swap", "letter", var a, "with", "letter", var b]: { if (a.Length != 1 || b.Length != 1 || !s.Contains(a) || !s.Contains(b)) throw new ArgumentException("Unknown letter"); return new string(s.Select(c => c == a[0] ? b[0] : c == b[0] ? a[0] : c).ToArray()); }
        case ["rotate", var direction, var n, var unit] when (direction == "left" || direction == "right") && (unit == "step" || unit == "steps"): { int amount = int.Parse(n); if (amount < 0) throw new ArgumentException("Negative rotation"); return Rotate(s, (amount % s.Length) * (direction == "left" ? -1 : 1) * (inverse ? -1 : 1)); }
        case ["rotate", "based", "on", "position", "of", "letter", var c]:
            {
                if (c.Length != 1 || !s.Contains(c)) throw new ArgumentException("Unknown letter");
                if (inverse) { var candidates = Enumerable.Range(0, s.Length).Select(i => Rotate(s, i)).Where(p => Apply(p, line, false) == s).Distinct().ToArray(); if (candidates.Length != 1) throw new ArgumentException("Ambiguous or impossible rotate inversion"); return candidates[0]; }
                int i = s.IndexOf(c, StringComparison.Ordinal); return Rotate(s, 1 + i + (i >= 4 ? 1 : 0));
            }
        case ["reverse", "positions", var a, "through", var b]: { int x = Index(a), y = Index(b); if (x > y) throw new ArgumentException("Reversed bounds"); var c = s.ToCharArray(); Array.Reverse(c, x, y - x + 1); return new string(c); }
        case ["move", "position", var a, "to", "position", var b]: { int x = Index(a), y = Index(b); if (inverse) (x, y) = (y, x); return s.Remove(x, 1).Insert(y, s[x].ToString()); }
        default: throw new ArgumentException("Invalid instruction");
    }
}
static string Solve(string source, string password, bool inverse)
{
    if (password.Length == 0 || password.Distinct().Count() != password.Length) throw new ArgumentException("Password requires distinct letters");
    var lines = source.Split('\n').Select(x => x.Trim()).Where(x => x != ""); if (inverse) lines = lines.Reverse(); foreach (var line in lines) password = Apply(password, line, inverse); return password;
}
if (Solve("swap position 0 with position 7\nmove position 1 to position 6", "abcdefgh", false) != "hcdefgba") throw new Exception("Assertion failed");
string op = "rotate based on position of letter d";
if (Solve(op, Solve(op, "abcdefgh", false), true) != "abcdefgh") throw new Exception("Inverse failed");
bool ambiguous = false; try { Solve("rotate based on position of letter a", "abcde", true); } catch (ArgumentException) { ambiguous = true; }
if (!ambiguous) throw new Exception("Ambiguity accepted");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), "abcdefgh", false));
