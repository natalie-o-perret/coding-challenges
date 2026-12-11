using System;
using System.Linq;

public static class Solver
{
    public static string Dance(string source, int size, int rounds)
    {
        var positions = Enumerable.Range(0, size).ToArray();
        var labels = Enumerable.Range(0, size).ToArray();
        foreach (var move in source.Trim().Split(','))
        {
            var args = move[1..];
            switch (move[0])
            {
                case 's':
                    int amount = int.Parse(args);
                    if (amount < 0) throw new FormatException();
                    int shift = amount % size;
                    var copy = (int[])positions.Clone();
                    for (int i = 0; i < size; i++) positions[(i + shift) % size] = copy[i];
                    break;
                case 'x':
                    var pair = args.Split('/').Select(int.Parse).ToArray();
                    if (pair.Length != 2 || pair.Any(n => n < 0 || n >= size)) throw new FormatException();
                    (positions[pair[0]], positions[pair[1]]) = (positions[pair[1]], positions[pair[0]]);
                    break;
                case 'p':
                    var names = args.Split('/');
                    if (names.Length != 2 || names.Any(n => n.Length != 1)) throw new FormatException();
                    int a = names[0][0] - 'a', b = names[1][0] - 'a';
                    if (a < 0 || b < 0 || a >= size || b >= size) throw new FormatException();
                    for (int i = 0; i < size; i++) labels[i] = labels[i] == a ? b : labels[i] == b ? a : labels[i];
                    break;
                default: throw new FormatException();
            }
        }
        int Power(int[] permutation, int index)
        {
            int length = 1, node = permutation[index];
            while (node != index) { length++; node = permutation[node]; }
            node = index;
            for (int i = 0; i < rounds % length; i++) node = permutation[node];
            return node;
        }
        return new string(Enumerable.Range(0, size).Select(i => (char)('a' + Power(labels, Power(positions, i)))).ToArray());
    }
    public static string Solve(string source, int part) => Dance(source, 16, part == 1 ? 1 : 1000000000);
}
