using System;
using System.IO;
using System.Linq;

int Solve(string source, int steps, bool stuck = false)
{
    var rows = source.TrimEnd('\r', '\n').Split('\n').Select(line => line.TrimEnd('\r')).ToArray();
    int height = rows.Length,
        width = rows[0].Length;
    if (
        steps < 0
        || width == 0
        || rows.Any(row => row.Length != width || row.Any(c => c != '#' && c != '.'))
    )
        throw new FormatException("Invalid grid or step count");
    bool Corner(int x, int y) => (x == 0 || x == width - 1) && (y == 0 || y == height - 1);
    var lights = new bool[height, width];
    for (int y = 0; y < height; y++)
    for (int x = 0; x < width; x++)
        lights[y, x] = rows[y][x] == '#' || (stuck && Corner(x, y));
    for (int step = 0; step < steps; step++)
    {
        var next = new bool[height, width];
        for (int y = 0; y < height; y++)
        for (int x = 0; x < width; x++)
        {
            int neighbours = 0;
            for (int dy = -1; dy <= 1; dy++)
            for (int dx = -1; dx <= 1; dx++)
            {
                int nx = x + dx,
                    ny = y + dy;
                if (
                    (dx != 0 || dy != 0)
                    && nx >= 0
                    && nx < width
                    && ny >= 0
                    && ny < height
                    && lights[ny, nx]
                )
                    neighbours++;
            }
            next[y, x] =
                (stuck && Corner(x, y)) || neighbours == 3 || (neighbours == 2 && lights[y, x]);
        }
        lights = next;
    }
    return lights.Cast<bool>().Count(on => on);
}

void Check(bool condition)
{
    if (!condition)
        throw new Exception("Self-check failed");
}

string sample = ".#.#.#\n...##.\n#....#\n..#...\n#.#..#\n####..";
Check(Solve(sample, 4) == 4);
Check(Solve(sample, 5, true) == 17);
Check(Solve("...\n...\n...", 100) == 0);
Check(Solve("...\n...\n...", 100, true) == 4);
Check(Solve("...\n...\n...", 0, true) == 4);
Check(Solve("###\n...", 1) == 2);
Check(Solve("###", 1) == 1);
Check(Solve(".", 100, true) == 1);
Check(Solve("...", 100, true) == 2);
Check(Solve(".\n.\n.", 100, true) == 2);
Check(Solve("#", 1) == 0);
foreach (string invalid in new[] { "", "..\n.", ".x", " ." })
{
    bool rejected = false;
    try
    {
        Solve(invalid, 1);
    }
    catch (FormatException)
    {
        rejected = true;
    }
    Check(rejected);
}
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), 100, true)}");
