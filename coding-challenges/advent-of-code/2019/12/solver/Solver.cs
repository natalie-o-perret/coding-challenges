using System.Numerics;
using System.Text.RegularExpressions;

public static class Solver
{
    public static long[][] Parse(string text)
    {
        var moons = text.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).Select(line =>
        {
            var m = Regex.Match(line, @"^<x=(-?\d+), y=(-?\d+), z=(-?\d+)>$");
            if (!m.Success) throw new ArgumentException("Invalid moon");
            return Enumerable.Range(1, 3).Select(i => long.Parse(m.Groups[i].Value)).ToArray();
        }).ToArray();
        if (moons.Length == 0) throw new ArgumentException("No moons");
        return moons;
    }

    public static long Energy(long[][] moons, int steps)
    {
        if (steps < 0) throw new ArgumentException("Negative steps");
        var p = moons.Select(x => x.ToArray()).ToArray();
        var v = moons.Select(_ => new long[3]).ToArray();
        for (int t = 0; t < steps; t++)
        {
            for (int a = 0; a < p.Length; a++) for (int b = 0; b < a; b++) for (int k = 0; k < 3; k++)
            {
                int d = p[b][k].CompareTo(p[a][k]);
                v[a][k] += d; v[b][k] -= d;
            }
            for (int a = 0; a < p.Length; a++) for (int k = 0; k < 3; k++) p[a][k] += v[a][k];
        }
        return p.Zip(v, (x, y) => x.Sum(Math.Abs) * y.Sum(Math.Abs)).Sum();
    }

    public static BigInteger Period(long[][] moons)
    {
        BigInteger result = 1;
        for (int axis = 0; axis < 3; axis++)
        {
            var initial = moons.Select(p => p[axis]).ToArray();
            var p = initial.ToArray(); var v = new long[p.Length];
            BigInteger count = 0;
            do
            {
                for (int a = 0; a < p.Length; a++) for (int b = 0; b < a; b++)
                {
                    int d = p[b].CompareTo(p[a]); v[a] += d; v[b] -= d;
                }
                for (int a = 0; a < p.Length; a++) p[a] += v[a];
                count++;
            } while (!p.SequenceEqual(initial) || v.Any(x => x != 0));
            result = result / BigInteger.GreatestCommonDivisor(result, count) * count;
        }
        return result;
    }

    public static string Solve(string text, int part) => part == 1 ? Energy(Parse(text), 1000).ToString() : Period(Parse(text)).ToString();
    public static void SelfTest()
    {
        var p = Parse("<x=-1, y=0, z=2>\n<x=2, y=-10, z=-7>\n<x=4, y=-8, z=8>\n<x=3, y=5, z=-1>");
        if (Energy(p, 10) != 179 || Period(p) != 2772 || Period([[0, 0, 0]]) != 1) throw new Exception("Moon assertion failed");
    }
}
