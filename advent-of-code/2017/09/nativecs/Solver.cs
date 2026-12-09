using System;

public static class Solver
{
    public static long Solve(string source, int part)
    {
        long depth = 0, score = 0, garbage = 0;
        bool inside = false, cancel = false;
        foreach (char c in source.Trim())
        {
            if (cancel) cancel = false;
            else if (inside)
            {
                if (c == '!') cancel = true;
                else if (c == '>') inside = false;
                else garbage++;
            }
            else if (c == '<') inside = true;
            else if (c == '{') score += ++depth;
            else if (c == '}') { if (--depth < 0) throw new FormatException(); }
            else if (c != ',') throw new FormatException();
        }
        if (depth != 0 || inside || cancel) throw new FormatException();
        return part == 1 ? score : garbage;
    }
}
