using System;
using System.Linq;
public static class Puzzle
{
    public static long Solve(string text, int part)
    {
        var outputs = IntcodeVm.Execute(IntcodeVm.Parse(text), [part == 1 ? 1 : 5]);
        if (outputs.Length == 0 || part == 1 && outputs.SkipLast(1).Any(x => x != 0)) throw new ArgumentException("failed diagnostic");
        return outputs[^1];
    }
    public static bool Check() => Solve("3,0,4,0,99", 1) == 1 && Solve("3,0,4,0,99", 2) == 5 && IntcodeVm.Execute([3, 9, 8, 9, 10, 9, 4, 9, 99, -1, 8], [8])[0] == 1;
}
