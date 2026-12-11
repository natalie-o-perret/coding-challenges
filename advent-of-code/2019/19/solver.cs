using System;
using System.Linq;

public static class Day
{
    static bool Beam(long[] program, int x, int y)
    {
        var result = IntcodeVm.Execute(program, new long[] { x, y });
        if (result.Length != 1 || result[0] < 0 || result[0] > 1) throw new ArgumentException("Beam must return one boolean");
        return result[0] == 1;
    }
    public static int Square(Func<int, int, bool> probe, int size)
    {
        if (size <= 0) throw new ArgumentException("Invalid square size");
        int[] previous = [], older = [];
        for (int diagonal = 0; ; diagonal++)
        {
            var current = new int[diagonal + 1];
            for (int x = 0; x <= diagonal; x++)
            {
                int y = diagonal - x;
                if (probe(x, y)) current[x] = 1 + Math.Min(x > 0 ? previous[x - 1] : 0, Math.Min(y > 0 ? previous[x] : 0, x > 0 && y > 0 ? older[x - 1] : 0));
                if (current[x] >= size) return (x - size + 1) * 10000 + y - size + 1;
            }
            older = previous; previous = current;
        }
    }
    public static int Answer(string text, bool part2)
    {
        var program = IntcodeVm.Parse(text);
        if (part2) return Square((x, y) => Beam(program, x, y), 100);
        return Enumerable.Range(0, 50).Sum(y => Enumerable.Range(0, 50).Count(x => Beam(program, x, y)));
    }
    public static void Checks()
    {
        IntcodeVm.SelfTest();
        if (Square((x, y) => x >= y, 3) != 20000 || Square((x, y) => x >= 2 && y >= 1 && (x, y) != (3, 2), 2) != 20003 || !Beam(IntcodeVm.Parse("3,100,3,101,7,100,101,102,1008,102,0,102,4,102,99"), 4, 3)) throw new Exception("Beam self-check failed");
    }
}
