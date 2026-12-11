using System.Linq;
public static class Puzzle
{
    public static long Solve(string text, int part) => IntcodeVm.Execute(IntcodeVm.Parse(text), [part]).Last();
    public static bool Check()
    {
        long[] quine = [109, 1, 204, -1, 1001, 100, 1, 100, 1008, 100, 16, 101, 1006, 101, 0, 99];
        return IntcodeVm.Execute(quine, []).SequenceEqual(quine) && IntcodeVm.Execute([1102, 34915192, 34915192, 7, 4, 7, 99, 0], [])[0] == 1219070632396864 && Solve("109,1,203,2,204,2,99", 2) == 2;
    }
}
