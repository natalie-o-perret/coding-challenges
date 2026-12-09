using System;
using System.IO;
using System.Linq;

long Solve(string source, bool recursive)
{
    var text = string.Concat(source.Where(c => !char.IsWhiteSpace(c)));
    long Length(int start, int end)
    {
        long total = 0;
        for (int i = start; i < end;)
        {
            if (text[i] != '(') { total++; i++; continue; }
            int close = text.IndexOf(')', i, end - i);
            if (close < 0) throw new ArgumentException("Invalid marker");
            var fields = text[(i + 1)..close].Split('x');
            if (fields.Length != 2) throw new ArgumentException("Invalid marker");
            int size = int.Parse(fields[0]);
            long count = long.Parse(fields[1]);
            int next = checked(close + 1 + size);
            if (size < 0 || count < 0 || next > end) throw new ArgumentException("Invalid marker");
            total = checked(total + count * (recursive ? Length(close + 1, next) : size));
            i = next;
        }
        return total;
    }
    return Length(0, text.Length);
}
if (Solve("X(8x2)(3x3)ABCY", false) != 18 || Solve("X(8x2)(3x3)ABCY", true) != 20) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), Path.GetFileName(Environment.CurrentDirectory) == "02")}");
