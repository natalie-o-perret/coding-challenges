using System;
using System.Collections.Generic;
using System.Linq;
using System.Numerics;

public static class Solver
{
    static (int, Queue<int>) Game(IEnumerable<int> a, IEnumerable<int> b, bool recursive)
    {
        var left = new Queue<int>(a); var right = new Queue<int>(b); var seen = new HashSet<string>();
        while (left.Count > 0 && right.Count > 0)
        {
            string state = string.Join(",", left) + "/" + string.Join(",", right);
            if (!seen.Add(state)) { if (!recursive) throw new FormatException("Non-terminating ordinary combat"); return (1, left); }
            int x = left.Dequeue(), y = right.Dequeue();
            int winner = recursive && x <= left.Count && y <= right.Count ? Game(left.Take(x), right.Take(y), true).Item1 : x > y ? 1 : 2;
            if (winner == 1) { left.Enqueue(x); left.Enqueue(y); } else { right.Enqueue(y); right.Enqueue(x); }
        }
        return left.Count > 0 ? (1, left) : (2, right);
    }
    public static string Solve(string source, int part)
    {
        var blocks = source.Replace("\r\n", "\n").Trim().Split("\n\n"); if (blocks.Length != 2) throw new FormatException("Expected two players");
        var decks = new List<int[]>(); var all = new HashSet<int>();
        for (int p = 0; p < 2; p++)
        {
            var lines = blocks[p].Split('\n'); if (lines.Length < 2 || lines[0] != $"Player {p + 1}:") throw new FormatException("Invalid player");
            decks.Add(lines.Skip(1).Select(s => { if (s.Length == 0 || !s.All(char.IsAsciiDigit)) throw new FormatException("Invalid card"); int n = int.Parse(s); if (n <= 0 || !all.Add(n)) throw new FormatException("Invalid or duplicate card"); return n; }).ToArray());
        }
        var deck = Game(decks[0], decks[1], part == 2).Item2.Reverse(); BigInteger score = 0; int multiplier = 1;
        foreach (int card in deck) score += (BigInteger)card * multiplier++;
        return score.ToString();
    }
    public static void Check()
    {
        string text = "Player 1:\n9\n2\n6\n3\n1\n\nPlayer 2:\n5\n8\n4\n7\n10";
        if (Solve(text, 1) != "306" || Solve(text, 2) != "291" || Game([43, 19], [2, 29, 14], true).Item1 != 1) throw new Exception("Self-check failed");
    }
}
