using System.Globalization;
using System.Numerics;

public static class Tree
{
    sealed class Frame(int children, int metadata)
    {
        public int Children = children;
        public int Metadata = metadata;
        public List<BigInteger> Values = new();
    }

    public static (BigInteger Sum, BigInteger Value) Solve(string source)
    {
        var data = source
            .Split((char[])null, StringSplitOptions.RemoveEmptyEntries)
            .Select(t =>
            {
                if (t.Any(c => c < '0' || c > '9'))
                    throw new FormatException("Invalid integer");
                return BigInteger.Parse(t, CultureInfo.InvariantCulture);
            })
            .ToArray();
        int index = 0;
        Frame Header()
        {
            if (data.Length - index < 2)
                throw new FormatException("Truncated header");
            if (data[index] > int.MaxValue || data[index + 1] > int.MaxValue)
                throw new FormatException("Count overflow");
            var frame = new Frame((int)data[index], (int)data[index + 1]);
            index += 2;
            return frame;
        }
        var stack = new Stack<Frame>();
        stack.Push(Header());
        BigInteger total = 0,
            value = 0;
        while (stack.Count > 0)
        {
            var frame = stack.Peek();
            if (frame.Children > 0)
            {
                frame.Children--;
                stack.Push(Header());
                continue;
            }
            if (frame.Metadata > data.Length - index)
                throw new FormatException("Truncated metadata");
            value = 0;
            for (int end = index + frame.Metadata; index < end; index++)
            {
                var n = data[index];
                total += n;
                if (frame.Values.Count == 0)
                    value += n;
                else if (n > 0 && n <= frame.Values.Count)
                    value += frame.Values[(int)n - 1];
            }
            stack.Pop();
            if (stack.Count > 0)
                stack.Peek().Values.Add(value);
        }
        if (index != data.Length)
            throw new FormatException("Trailing data");
        return (total, value);
    }

    public static void Checks()
    {
        if (
            Solve("2 3 0 3 10 11 12 1 1 0 1 99 2 1 1 2")
            != (new BigInteger(138), new BigInteger(66))
        )
            throw new Exception("Sample assertion");
        if (Solve("1 3 0 1 7 0 1 2") != (new BigInteger(10), new BigInteger(7)))
            throw new Exception("Reference assertion");
        foreach (var s in new[] { "", "0", "0 1", "0 0 1", "-1 0", "0 -1" })
            try
            {
                Solve(s);
                throw new Exception("Malformed tree accepted");
            }
            catch (FormatException) { }
    }
}
