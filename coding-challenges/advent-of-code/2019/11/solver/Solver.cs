public static class Solver
{
    public static (Dictionary<(int X, int Y), long> Panels, HashSet<(int, int)> Painted) Paint(IEnumerable<long> program, long initial)
    {
        var vm = new IntcodeVm(program); var panels = new Dictionary<(int, int), long> { { (0, 0), initial } }; var painted = new HashSet<(int, int)>();
        int x = 0, y = 0, d = 0; long? pending = null; (int X, int Y)[] directions = [(0, -1), (1, 0), (0, 1), (-1, 0)];
        while (true)
        {
            var ev = vm.Run();
            switch (ev.State)
            {
                case VmState.Halted: if (pending != null) throw new Exception("Incomplete paint pair"); return (panels, painted);
                case VmState.Blocked: if (pending != null) throw new Exception("Input during paint pair"); vm.Inputs.Enqueue(panels.GetValueOrDefault((x, y))); break;
                case VmState.Output:
                    if (ev.Value is not (0 or 1)) throw new Exception("Invalid paint or turn");
                    if (pending == null) pending = ev.Value;
                    else { panels[(x, y)] = pending.Value; painted.Add((x, y)); d = (d + (ev.Value == 1 ? 1 : 3)) % 4; x += directions[d].X; y += directions[d].Y; pending = null; }
                    break;
            }
        }
    }
    public static string Render(Dictionary<(int X, int Y), long> panels)
    {
        var white = panels.Where(p => p.Value == 1).Select(p => p.Key).ToHashSet(); if (white.Count == 0) return "";
        return string.Join("\n", Enumerable.Range(white.Min(p => p.Y), white.Max(p => p.Y) - white.Min(p => p.Y) + 1).Select(y => new string(Enumerable.Range(white.Min(p => p.X), white.Max(p => p.X) - white.Min(p => p.X) + 1).Select(x => white.Contains((x, y)) ? '#' : ' ').ToArray()).TrimEnd()));
    }
    public static string Solve(string text, int part) { var (panels, painted) = Paint(IntcodeVm.Parse(text), part == 2 ? 1 : 0); return part == 1 ? painted.Count.ToString() : Render(panels); }
    public static void SelfTest() { var (panels, painted) = Paint([3, 100, 104, 1, 104, 1, 3, 100, 104, 1, 104, 0, 99], 0); if (painted.Count != 2 || Render(panels) != "##" || Render(Paint([104, 0, 104, 0, 99], 1).Panels) != "" || Paint([99], 1).Painted.Count != 0) throw new Exception("Paint assertion failed"); }
}
