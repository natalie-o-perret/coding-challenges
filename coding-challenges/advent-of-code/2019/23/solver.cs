using System;
using System.Collections.Generic;
using System.Linq;

public static class Day
{
    public static long Network(long[] program, bool part2, int count)
    {
        if (count <= 0) throw new ArgumentException("Empty network");
        var machines = Enumerable.Range(0, count).Select(i => { var vm = new IntcodeVm(program); vm.Inputs.Enqueue(i); return vm; }).ToArray();
        var buffers = Enumerable.Range(0, count).Select(_ => new List<long>()).ToArray();
        (long X, long Y)? nat = null; long? lastY = null;
        while (true)
        {
            bool activity = false;
            for (int i = 0; i < count; i++)
            {
                var vm = machines[i]; activity |= vm.Inputs.Count > 0; bool fedIdle = false, done = false;
                while (!done)
                {
                    var e = vm.Run();
                    switch (e.State)
                    {
                        case VmState.Output:
                            activity = true; buffers[i].Add(e.Value);
                            if (buffers[i].Count == 3)
                            {
                                long target = buffers[i][0], x = buffers[i][1], y = buffers[i][2]; buffers[i].Clear();
                                if (target == 255) { if (!part2) return y; nat = (x, y); }
                                else if (target >= 0 && target < count) { machines[(int)target].Inputs.Enqueue(x); machines[(int)target].Inputs.Enqueue(y); }
                                else throw new Exception("Invalid packet address");
                            }
                            break;
                        case VmState.Blocked:
                            if (fedIdle) done = true; else { vm.Inputs.Enqueue(-1); fedIdle = true; }
                            break;
                        case VmState.Halted: throw new Exception("NIC halted");
                        case VmState.Running: break;
                    }
                }
            }
            if (!activity && machines.All(vm => vm.Inputs.Count == 0) && buffers.All(b => b.Count == 0) && nat is { } packet)
            {
                machines[0].Inputs.Enqueue(packet.X); machines[0].Inputs.Enqueue(packet.Y);
                if (lastY == packet.Y) return packet.Y;
                lastY = packet.Y;
            }
        }
    }
    public static long Answer(string text, bool part2) => Network(IntcodeVm.Parse(text), part2, 50);
    public static void Checks()
    {
        IntcodeVm.SelfTest();
        var p = IntcodeVm.Parse("3,100,104,255,4,100,4,100,3,101,1008,101,-1,102,1005,102,8,3,103,104,255,1001,101,1,101,4,101,4,103,1105,1,8");
        if (Network(p, false, 2) != 0 || Network(p, true, 2) != 1 || Network(p, true, 1) != 0) throw new Exception("NAT self-check failed");
    }
}
