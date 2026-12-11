static string BestSquare(long serial, int maximum)
{
    if (serial < 0)
        throw new ArgumentException("Serial must be nonnegative");
    var sat = new int[301, 301];
    for (int y = 1; y <= 300; y++)
    for (int x = 1; x <= 300; x++)
    {
        long rack = x + 10;
        int power = (int)(checked((rack * y + serial) * rack) / 100 % 10) - 5;
        sat[y, x] = power + sat[y - 1, x] + sat[y, x - 1] - sat[y - 1, x - 1];
    }
    int best = int.MinValue,
        bx = 0,
        by = 0,
        bs = 0;
    for (int size = maximum == 3 ? 3 : 1; size <= maximum; size++)
    for (int y = size; y <= 300; y++)
    for (int x = size; x <= 300; x++)
    {
        int power = sat[y, x] - sat[y - size, x] - sat[y, x - size] + sat[y - size, x - size];
        if (power > best)
        {
            best = power;
            bx = x - size + 1;
            by = y - size + 1;
            bs = size;
        }
    }
    return maximum == 3 ? $"{bx},{by}" : $"{bx},{by},{bs}";
}
static string Solve(string source) => BestSquare(long.Parse(source.Trim()), 300);
if (BestSquare(18, 3) != "33,45" || Solve("18") != "90,269,16" || Solve("42") != "232,251,12")
    throw new Exception("Grid assertions failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
