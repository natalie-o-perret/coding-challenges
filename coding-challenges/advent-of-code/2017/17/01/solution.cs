using System;
using System.IO;
using System.Collections.Generic;

static int Spinlock(int step, int count)
{
    if (step < 0 || count < 0) throw new ArgumentOutOfRangeException();
    var buffer = new List<int> { 0 };
    int position = 0;
    for (int value = 1; value <= count; value++)
    {
        position = (int)(((long)position + step) % buffer.Count) + 1;
        buffer.Insert(position, value);
    }
    return buffer[(position + 1) % buffer.Count];
}
if (Spinlock(3, 2017) != 638 || Spinlock(0, 3) != 0) throw new Exception("Spinlock test");
Console.WriteLine($"C#: {Spinlock(int.Parse(File.ReadAllText("../input.txt")), 2017)}");
