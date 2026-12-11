using System;
using System.Linq;
using System.Numerics;

public static class Solver
{
    public static BigInteger Solve(string source, int part)
    {
        BigInteger x = 0,
            y = 0,
            dx = part == 1 ? 1 : 10,
            dy = part == 1 ? 0 : 1;
        foreach (var raw in source.Trim().Split('\n'))
        {
            var s = raw.TrimEnd('\r');
            if (s.Length < 2 || !s[1..].All(char.IsAsciiDigit))
                throw new ArgumentException("Invalid instruction");
            var n = BigInteger.Parse(s[1..]);
            if (s[0] == 'L' || s[0] == 'R')
            {
                if (n % 90 != 0)
                    throw new ArgumentException("Invalid rotation");
                int turns = (int)(((s[0] == 'L' ? n / 90 : -n / 90) % 4 + 4) % 4);
                for (int i = 0; i < turns; i++)
                    (dx, dy) = (-dy, dx);
            }
            else if (s[0] == 'F')
            {
                x += n * dx;
                y += n * dy;
            }
            else
            {
                (BigInteger a, BigInteger b) = s[0] switch
                {
                    'N' => (BigInteger.Zero, n),
                    'S' => (BigInteger.Zero, -n),
                    'E' => (n, BigInteger.Zero),
                    'W' => (-n, BigInteger.Zero),
                    _ => throw new ArgumentException("Invalid operation"),
                };
                if (part == 1)
                {
                    x += a;
                    y += b;
                }
                else
                {
                    dx += a;
                    dy += b;
                }
            }
        }
        return BigInteger.Abs(x) + BigInteger.Abs(y);
    }

    public static void Check()
    {
        const string s = "F10\nN3\nF7\nR90\nF11";
        if (Solve(s, 1) != 25 || Solve(s, 2) != 286 || Solve("L450\nF2", 1) != 2)
            throw new Exception("Assertion failed");
    }
}
