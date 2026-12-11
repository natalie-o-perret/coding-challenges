using System;
using System.Collections.Generic;
using System.Linq;
public static class Puzzle
{
    static IEnumerable<int[]> Permutations(int[] values)
    {
        if (values.Length == 0) { yield return []; yield break; }
        foreach (int value in values)
            foreach (var tail in Permutations(values.Where(x => x != value).ToArray())) yield return new[] { value }.Concat(tail).ToArray();
    }
    public static long Signal(long[] program, int[] phases, bool feedback)
    {
        if (!feedback)
        {
            long value = 0;
            foreach (int phase in phases) value = IntcodeVm.Execute(program, [phase, value]).Last();
            return value;
        }
        var machines = phases.Select(phase => { var vm = new IntcodeVm(program); vm.Inputs.Enqueue(phase); return vm; }).ToArray();
        machines[0].Inputs.Enqueue(0);
        long? last = null;
        while (!machines[4].Halted)
        {
            bool progress = false;
            for (int i = 0; i < 5; i++)
            {
                if (machines[i].Halted) continue;
                var e = machines[i].Run();
                if (e.State == VmState.Output) { machines[(i + 1) % 5].Inputs.Enqueue(e.Value); if (i == 4) last = e.Value; progress = true; }
                else if (e.State == VmState.Halted) progress = true;
            }
            if (!progress && !machines[4].Halted) throw new ArgumentException("amplifier deadlock");
        }
        return last ?? throw new ArgumentException("no feedback output");
    }
    public static long Solve(string text, int part)
    {
        var program = IntcodeVm.Parse(text);
        return Permutations(Enumerable.Range(part == 1 ? 0 : 5, 5).ToArray()).Max(p => Signal(program, p, part == 2));
    }
    public static bool Check() => Solve("3,15,3,16,1002,16,10,16,1,16,15,15,4,15,99,0,0", 1) == 43210 && Solve("3,26,1001,26,-4,26,3,27,1002,27,2,27,1,27,26,27,4,27,1001,28,-1,28,1005,28,6,99,0,0,5", 2) == 139629729;
}
