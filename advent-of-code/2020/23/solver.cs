using System;
using System.Linq;
using System.Text;

public static class Solver
{
    static int[] Cups(string source, int total, int moves)
    {
        string text = source.Trim(); if (text.Any(c => c < '1' || c > '9')) throw new FormatException("Invalid labels");
        var labels = text.Select(c => c - '0').ToArray();
        if (labels.Length < 4 || !labels.Order().SequenceEqual(Enumerable.Range(1, labels.Length)) || total < labels.Length || moves < 0) throw new FormatException("Labels must permute 1 through cup count");
        var links = new int[total + 1]; int previous = labels[0];
        foreach (int label in labels.Skip(1)) { links[previous] = label; previous = label; }
        for (int label = labels.Length + 1; label <= total; label++) { links[previous] = label; previous = label; }
        links[previous] = labels[0]; int current = labels[0];
        for (int move = 0; move < moves; move++)
        {
            int a = links[current], b = links[a], c = links[b], destination = current == 1 ? total : current - 1;
            while (destination == a || destination == b || destination == c) destination = destination == 1 ? total : destination - 1;
            links[current] = links[c]; links[c] = links[destination]; links[destination] = a; current = links[current];
        }
        return links;
    }
    public static string Solve(string source, int part)
    {
        if (part == 2) { var links = Cups(source, 1000000, 10000000); return ((long)links[1] * links[links[1]]).ToString(); }
        var small = Cups(source, source.Trim().Length, 100); var answer = new StringBuilder();
        for (int label = small[1]; label != 1; label = small[label]) answer.Append(label);
        return answer.ToString();
    }
    public static void Check()
    {
        var links = Cups("389125467", 9, 10);
        if (links[1] != 9 || links[9] != 2 || Solve("389125467", 1) != "67384529" || Cups("1234", 4, 1)[1] != 2) throw new Exception("Self-check failed");
    }
}
