namespace AoC2022;

public static class Day10
{
    public static string Solve(string input, int part)
    {
        int cycle = 0, x = 1, strength = 0;
        var pixels = new List<char>();
        void Tick() { pixels.Add(Math.Abs(cycle % 40 - x) <= 1 ? '#' : '.'); cycle++; if (cycle <= 220 && (cycle - 20) % 40 == 0) strength += cycle * x; }
        foreach (var line in input.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
        {
            Tick();
            if (line.StartsWith("addx ")) { Tick(); x += int.Parse(line[5..]); }
            else if (line != "noop") throw new FormatException();
        }
        return part == 1 ? strength.ToString() : string.Join('\n', pixels.Chunk(40).Select(a => new string(a)));
    }
}
