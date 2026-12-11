using System;
public static class Puzzle
{
    public static long Alarm(long[] program, int noun, int verb)
    {
        var vm = new IntcodeVm(program);
        vm.Memory[1] = noun; vm.Memory[2] = verb;
        while (true)
        {
            var e = vm.Run();
            if (e.State == VmState.Halted) return vm.Memory.GetValueOrDefault(0);
            if (e.State == VmState.Blocked) throw new ArgumentException("unexpected input");
        }
    }
    public static long Search(long[] program, long target)
    {
        for (int noun = 0; noun < 100; noun++)
            for (int verb = 0; verb < 100; verb++)
                if (Alarm(program, noun, verb) == target) return 100 * noun + verb;
        throw new ArgumentException("no noun and verb");
    }
    public static long Solve(string text, int part) => part == 1 ? Alarm(IntcodeVm.Parse(text), 12, 2) : Search(IntcodeVm.Parse(text), 19690720);
    public static bool Check() => Alarm([1, 0, 0, 0, 99], 0, 0) == 2 && Search([1, 0, 0, 0, 99], 2) == 0;
}
