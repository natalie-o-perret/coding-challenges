using System;
using System.IO;

static long AfterZero(long step, long count)
{
    if (step < 0 || count < 0) throw new ArgumentOutOfRangeException();
    long position = 0, answer = 0;
    for (long value = 1; value <= count; value++)
    {
        position = (position + step % value) % value + 1;
        if (position == 1) answer = value;
    }
    return answer;
}
if (AfterZero(3, 9) != 9 || AfterZero(0, 9) != 1) throw new Exception("Spinlock test");
Console.WriteLine($"C#: {AfterZero(long.Parse(File.ReadAllText("../input.txt")), 50_000_000)}");
