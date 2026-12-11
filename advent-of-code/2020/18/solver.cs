using System;
using System.Linq;
using System.Numerics;

public static class Solver
{
    public static string Solve(string source, int part)
    {
        var lines = source.TrimEnd('\r', '\n').Split('\n');
        if (lines.Any(string.IsNullOrWhiteSpace)) throw new FormatException("Expected expressions");
        BigInteger total = 0;
        foreach (var line in lines)
        {
            int at = 0;
            void Space() { while (at < line.Length && char.IsWhiteSpace(line[at])) at++; }
            BigInteger Expression(int minimum)
            {
                Space();
                if (at == line.Length) throw new FormatException("Missing operand");
                BigInteger value;
                if (line[at] == '(')
                {
                    at++; value = Expression(0); Space();
                    if (at == line.Length || line[at++] != ')') throw new FormatException("Missing parenthesis");
                }
                else
                {
                    int start = at;
                    while (at < line.Length && char.IsAsciiDigit(line[at])) at++;
                    if (start == at) throw new FormatException("Expected number");
                    value = BigInteger.Parse(line[start..at]);
                }
                while (true)
                {
                    Space();
                    if (at == line.Length || (line[at] != '+' && line[at] != '*')) break;
                    char op = line[at]; int precedence = part == 2 && op == '+' ? 2 : 1;
                    if (precedence < minimum) break;
                    at++; var right = Expression(precedence + 1);
                    value = op == '+' ? value + right : value * right;
                }
                return value;
            }
            total += Expression(0); Space();
            if (at != line.Length) throw new FormatException("Trailing tokens");
        }
        return total.ToString();
    }
    public static void Check()
    {
        if (Solve("1 + 2 * 3 + 4 * 5 + 6", 1) != "71" || Solve("1 + 2 * 3 + 4 * 5 + 6", 2) != "231" || Solve("12 * (3 + 4)", 2) != "84") throw new Exception("Self-check failed");
    }
}
