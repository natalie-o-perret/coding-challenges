using System.Numerics;
namespace AoC2022;

public static class Day21
{
    readonly record struct Rational
    {
        public BigInteger N { get; }
        public BigInteger D { get; }
        public Rational(BigInteger n, BigInteger d) { if (d == 0) throw new DivideByZeroException(); if (d < 0) { n = -n; d = -d; } var g = BigInteger.GreatestCommonDivisor(n, d); N = n / g; D = d / g; }
        public static Rational operator +(Rational a, Rational b) => new(a.N * b.D + b.N * a.D, a.D * b.D);
        public static Rational operator -(Rational a, Rational b) => new(a.N * b.D - b.N * a.D, a.D * b.D);
        public static Rational operator *(Rational a, Rational b) => new(a.N * b.N, a.D * b.D);
        public static Rational operator /(Rational a, Rational b) => new(a.N * b.D, a.D * b.N);
    }
    public static BigInteger Solve(string input, int part)
    {
        var nodes = input.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(l => l.Split(": ", 2)).ToDictionary(p => p[0], p => p[1].Trim().Split(' '));
        Rational Apply(Rational a, string op, Rational b) => op switch { "+" => a + b, "-" => a - b, "*" => a * b, "/" => a / b, _ => throw new FormatException() };
        Rational Eval(string name, Rational? human = null)
        { if (name == "humn" && human.HasValue) return human.Value; var p = nodes[name]; return p.Length == 1 ? new(BigInteger.Parse(p[0]), 1) : Apply(Eval(p[0], human), p[1], Eval(p[2], human)); }
        bool Depends(string name) { if (name == "humn") return true; var p = nodes[name]; return p.Length == 3 && (Depends(p[0]) || Depends(p[2])); }
        Rational Invert(string name, Rational target)
        {
            if (name == "humn") return target;
            var p = nodes[name]; bool left = Depends(p[0]), right = Depends(p[2]);
            if (left == right) throw new ArgumentException("Inversion needs one dependent operand");
            var c = Eval(p[left ? 2 : 0]);
            var next = p[1] switch { "+" => target - c, "-" => left ? target + c : c - target, "*" => target / c, "/" => left ? target * c : c / target, _ => throw new FormatException() };
            return Invert(p[left ? 0 : 2], next);
        }
        Rational result;
        if (part == 1) result = Eval("root");
        else
        {
            var root = nodes["root"]; bool left = Depends(root[0]);
            if (left == Depends(root[2])) throw new ArgumentException("Root needs one dependent side");
            result = Invert(root[left ? 0 : 2], Eval(root[left ? 2 : 0]));
            if (Eval(root[0], result) != Eval(root[2], result)) throw new ArgumentException("Invalid candidate");
        }
        if (result.D != 1) throw new ArgumentException("Answer is not integral");
        return result.N;
    }
}
