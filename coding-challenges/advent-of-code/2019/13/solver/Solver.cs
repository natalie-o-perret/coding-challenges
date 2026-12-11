public static class Solver
{
    public static (int Blocks, long Score) Play(IEnumerable<long> program, bool free)
    {
        var vm = new IntcodeVm(program); if (free) vm.Memory[0] = 2;
        var tiles = new Dictionary<(long, long), long>(); var pending = new List<long>(); long score = 0, ball = 0, paddle = 0;
        while (true)
        {
            var ev = vm.Run(); switch (ev.State)
            {
                case VmState.Halted: if (pending.Count != 0) throw new Exception("Incomplete tile"); return (tiles.Values.Count(t => t == 2), score);
                case VmState.Blocked: if (!free || pending.Count != 0) throw new Exception("Unexpected joystick input"); vm.Inputs.Enqueue(ball.CompareTo(paddle)); break;
                case VmState.Output: pending.Add(ev.Value); if (pending.Count == 3) { var (x, y, tile) = (pending[0], pending[1], pending[2]); if (x == -1 && y == 0) score = tile; else { if (x < 0 || y < 0 || tile < 0 || tile > 4) throw new Exception("Invalid tile"); tiles[(x, y)] = tile; if (tile == 3) paddle = x; if (tile == 4) ball = x; } pending.Clear(); } break;
            }
        }
    }
    public static string Solve(string text, int part) { var (blocks, score) = Play(IntcodeVm.Parse(text), part == 2); return (part == 1 ? blocks : score).ToString(); }
    public static void SelfTest() { if (Play([104, 0, 104, 0, 104, 2, 104, 0, 104, 0, 104, 0, 99], false) != (0, 0) || Play([2, 50, 51, 52, 104, 2, 104, 0, 104, 4, 3, 53, 104, -1, 104, 0, 4, 53, 99], true) != (0, 1)) throw new Exception("Arcade assertion failed"); }
}
