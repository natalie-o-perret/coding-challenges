using System.Text.Json;
namespace AoC2022;

public static class Day13
{
    static int Compare(JsonElement a, JsonElement b)
    {
        if (a.ValueKind == JsonValueKind.Number && b.ValueKind == JsonValueKind.Number) return a.GetInt64().CompareTo(b.GetInt64());
        var aa = a.ValueKind == JsonValueKind.Array ? a.EnumerateArray().ToArray() : [a];
        var bb = b.ValueKind == JsonValueKind.Array ? b.EnumerateArray().ToArray() : [b];
        for (int i = 0; i < Math.Min(aa.Length, bb.Length); i++) { int c = Compare(aa[i], bb[i]); if (c != 0) return c; }
        return aa.Length.CompareTo(bb.Length);
    }
    public static int Solve(string input, int part)
    {
        var packets = input.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).Select(l => JsonDocument.Parse(l).RootElement.Clone()).ToList();
        if (part == 1) return packets.Chunk(2).Select((p, i) => Compare(p[0], p[1]) < 0 ? i + 1 : 0).Sum();
        var marked = packets.Select((p, i) => (p, id: i)).ToList();
        int n = marked.Count;
        marked.Add((JsonDocument.Parse("[[2]]").RootElement.Clone(), n));
        marked.Add((JsonDocument.Parse("[[6]]").RootElement.Clone(), n + 1));
        return marked.OrderBy(p => p.p, Comparer<JsonElement>.Create(Compare)).Select((p, i) => p.id >= n ? i + 1 : 1).Aggregate(1, (a, b) => a * b);
    }
}
