public static class Solver
{
    public static long Solve(string source, bool whole)
    {
        string text = source.Trim();
        if (text.Length == 0 || text.Any(c => c < '0' || c > '9')) throw new ArgumentException("Invalid disk map");
        int[] sizes = text.Select(c => c - '0').ToArray();
        int[] disk = sizes.SelectMany((n, i) => Enumerable.Repeat(i % 2 == 0 ? i / 2 : -1, n)).ToArray();
        if (whole)
        {
            for (int id = (sizes.Length - 1) / 2; id >= 0; id--)
            {
                int n = sizes[2 * id];
                if (n == 0) continue;
                int start = Array.IndexOf(disk, id);
                for (int p = 0; p < start;)
                {
                    if (disk[p] != -1) { p++; continue; }
                    int end = p;
                    while (end < start && disk[end] == -1) end++;
                    if (end - p >= n)
                    {
                        for (int j = 0; j < n; j++) { disk[p + j] = id; disk[start + j] = -1; }
                        break;
                    }
                    p = end;
                }
            }
        }
        else
        {
            int l = 0, r = disk.Length - 1;
            while (l < r)
                if (disk[l] >= 0) l++;
                else if (disk[r] < 0) r--;
                else { disk[l] = disk[r]; disk[r] = -1; }
        }
        return disk.Select((id, i) => id < 0 ? 0L : (long)i * id).Sum();
    }
}
