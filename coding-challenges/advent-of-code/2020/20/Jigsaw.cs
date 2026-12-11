using System.Globalization;
using System.Numerics;

public static class Jigsaw
{
    private sealed record Variant(int Tile, BigInteger Id, string[] Grid,
        string Top, string Bottom, string Left, string Right);

    private static string[] Rotate(string[] grid) => Enumerable.Range(0, grid[0].Length)
        .Select(x => new string(grid.Reverse().Select(row => row[x]).ToArray())).ToArray();

    private static IEnumerable<string[]> Orientations(string[] grid)
    {
        foreach (var original in new[] { grid, grid.Select(row => new string(row.Reverse().ToArray())).ToArray() })
        {
            var image = original;
            for (var rotation = 0; rotation < 4; rotation++)
            {
                yield return image;
                image = Rotate(image);
            }
        }
    }

    private static (Variant[] Placed, int Width) Arrange(string source)
    {
        var blocks = source.Replace("\r\n", "\n").Trim().Split("\n\n");
        var all = new List<Variant>();
        var identifiers = new HashSet<BigInteger>();
        var byTop = new Dictionary<string, List<int>>();
        var byLeft = new Dictionary<string, List<int>>();
        var size = 0;
        for (var tile = 0; tile < blocks.Length; tile++)
        {
            var lines = blocks[tile].Split('\n');
            var header = lines[0];
            if (!header.StartsWith("Tile ") || !header.EndsWith(':'))
                throw new FormatException("Expected Tile <positive id>:");
            var label = header[5..^1];
            if (!BigInteger.TryParse(label, NumberStyles.None, CultureInfo.InvariantCulture, out var id)
                || id <= 0 || !identifiers.Add(id))
                throw new FormatException("Invalid or duplicate tile id");
            var grid = lines[1..];
            if (grid.Length < 3 || (size != 0 && size != grid.Length))
                throw new FormatException("Tile dimensions differ or smaller than 3");
            size = grid.Length;
            if (grid.Any(row => row.Length != size || row.Any(c => c != '.' && c != '#')))
                throw new FormatException("Tiles must be square . and # grids");
            foreach (var image in Orientations(grid))
            {
                var v = new Variant(tile, id, image, image[0], image[^1],
                    new string(image.Select(row => row[0]).ToArray()),
                    new string(image.Select(row => row[^1]).ToArray()));
                if (!byTop.TryGetValue(v.Top, out var tops)) byTop[v.Top] = tops = [];
                if (!byLeft.TryGetValue(v.Left, out var lefts)) byLeft[v.Left] = lefts = [];
                tops.Add(all.Count);
                lefts.Add(all.Count);
                all.Add(v);
            }
        }
        var width = (int)Math.Sqrt(blocks.Length);
        if (width * width != blocks.Length) throw new FormatException("Expected square tile count");
        var placed = new Variant[blocks.Length];
        var used = new bool[blocks.Length];
        bool Search(int position)
        {
            if (position == placed.Length) return true;
            IEnumerable<int> candidates = Enumerable.Range(0, all.Count);
            if (position % width != 0)
                candidates = byLeft.GetValueOrDefault(placed[position - 1].Right) ?? [];
            else if (position >= width)
                candidates = byTop.GetValueOrDefault(placed[position - width].Bottom) ?? [];
            foreach (var index in candidates)
            {
                var v = all[index];
                if (used[v.Tile] || (position >= width && v.Top != placed[position - width].Bottom)) continue;
                used[v.Tile] = true;
                placed[position] = v;
                if (Search(position + 1)) return true;
                used[v.Tile] = false;
            }
            return false;
        }
        if (!Search(0)) throw new FormatException("No complete tile arrangement");
        return (placed, width);
    }

    private static readonly string[] Monster = ["                  # ", "#    ##    ##    ###", " #  #  #  #  #  #   "];

    private static HashSet<(int Row, int Column)> MonsterCells(string[] image)
    {
        var covered = new HashSet<(int, int)>();
        for (var y = 0; y + 3 <= image.Length; y++)
            for (var x = 0; x + 20 <= image[0].Length; x++)
            {
                var cells = new List<(int Row, int Column)>();
                for (var dy = 0; dy < 3; dy++)
                    for (var dx = 0; dx < 20; dx++)
                        if (Monster[dy][dx] == '#') cells.Add((y + dy, x + dx));
                if (cells.All(p => image[p.Row][p.Column] == '#')) covered.UnionWith(cells);
            }
        return covered;
    }

    private static int Roughness(string[] image) => image.Sum(row => row.Count(c => c == '#'))
        - Orientations(image).Max(grid => MonsterCells(grid).Count);

    public static string Solve(string source, int part)
    {
        var (placed, width) = Arrange(source);
        if (part == 1)
            return new[] { 0, width - 1, placed.Length - width, placed.Length - 1 }
                .Aggregate(BigInteger.One, (product, index) => product * placed[index].Id).ToString();
        if (part != 2) throw new ArgumentOutOfRangeException(nameof(part));
        var size = placed[0].Grid.Length;
        var image = new List<string>();
        for (var row = 0; row < width; row++)
            for (var y = 1; y < size - 1; y++)
                image.Add(string.Concat(Enumerable.Range(0, width).Select(column => placed[row * width + column].Grid[y][1..^1])));
        return Roughness(image.ToArray()).ToString();
    }

    public static void Check()
    {
        var tiny = string.Join("\n\n", Enumerable.Range(1, 4).Select(id => $"Tile {id}:\n...\n.#.\n..."));
        if (Solve(tiny, 1) != "24" || Solve(tiny, 2) != "4") throw new Exception("Arrangement assertion");
        var image = Enumerable.Range(0, 3).Select(_ => new string('.', 21).ToCharArray()).ToArray();
        for (var offset = 0; offset < 2; offset++)
            for (var y = 0; y < 3; y++)
                for (var x = 0; x < 20; x++)
                    if (Monster[y][x] == '#') image[y][x + offset] = '#';
        var grid = image.Select(row => new string(row)).ToArray();
        if (Roughness(grid) != 0 || MonsterCells(grid).Count <= 15) throw new Exception("Overlapping monster assertion");
        string[] rectangle = ["#..", ".##"];
        if (!Rotate(Rotate(Rotate(Rotate(rectangle)))).SequenceEqual(rectangle)) throw new Exception("Rotation assertion");
    }
}
