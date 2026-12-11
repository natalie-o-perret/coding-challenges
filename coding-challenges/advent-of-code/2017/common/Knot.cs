using System.Text;

public static class Knot
{
    public static int[] Sparse(IEnumerable<int> lengths, int size = 256, int rounds = 1)
    {
        int[] input = lengths.ToArray();
        if (size < 1 || rounds < 0 || input.Any(n => n < 0 || n > size))
            throw new ArgumentException("Invalid knot lengths, size or rounds");
        int[] values = Enumerable.Range(0, size).ToArray();
        int position = 0, skip = 0;
        for (int round = 0; round < rounds; round++)
        {
            foreach (int length in input)
            {
                for (int i = 0; i < length / 2; i++)
                {
                    int a = (position + i) % size, b = (position + length - 1 - i) % size;
                    (values[a], values[b]) = (values[b], values[a]);
                }
                position = (position + length + skip) % size;
                skip = (skip + 1) % size;
            }
        }
        return values;
    }

    public static byte[] Hash(string text)
    {
        int[] values = Sparse(Encoding.UTF8.GetBytes(text).Select(n => (int)n).Concat([17, 31, 73, 47, 23]), 256, 64);
        return values.Chunk(16).Select(block => (byte)block.Aggregate(0, (a, b) => a ^ b)).ToArray();
    }
}
