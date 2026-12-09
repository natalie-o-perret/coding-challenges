using System.Diagnostics;

public enum VmState { Output, Blocked, Halted, Running }
public readonly record struct VmEvent(VmState State, long Value = 0);

public sealed class IntcodeVm
{
    public Dictionary<long, long> Memory { get; private set; }
    public Queue<long> Inputs { get; private set; } = new();
    public bool Halted { get; private set; }
    private long ip, relativeBase;

    public IntcodeVm(IEnumerable<long> program) => Memory = program.Select((v, i) => (v, i)).ToDictionary(x => (long)x.i, x => x.v);

    public static long[] Parse(string source) => source.Trim().Split(',').Select(s => long.Parse(s.Trim(), System.Globalization.CultureInfo.InvariantCulture)).ToArray();

    public IntcodeVm Copy() => new(Array.Empty<long>())
    {
        Memory = new(Memory),
        Inputs = new(Inputs),
        ip = ip,
        relativeBase = relativeBase,
        Halted = Halted
    };

    public long Read(long address)
    {
        if (address < 0) throw new InvalidOperationException("Negative Intcode address");
        return Memory.GetValueOrDefault(address);
    }

    public void Write(long address, long value)
    {
        if (address < 0) throw new InvalidOperationException("Negative Intcode address");
        Memory[address] = value;
    }

    private long Address(long instruction, int offset, bool writing = false)
    {
        long divisor = offset switch { 1 => 100, 2 => 1000, 3 => 10000, _ => throw new ArgumentOutOfRangeException(nameof(offset)) };
        long raw = Read(ip + offset);
        long result = (instruction / divisor % 10) switch
        {
            0 => raw,
            2 => relativeBase + raw,
            1 when !writing => ip + offset,
            _ => throw new InvalidOperationException("Invalid Intcode parameter mode")
        };
        if (result < 0) throw new InvalidOperationException("Negative Intcode address");
        return result;
    }

    private long Value(long instruction, int offset) => Read(Address(instruction, offset));

    public VmEvent Run()
    {
        while (true)
        {
            var result = RunLimited(long.MaxValue);
            if (result.State != VmState.Running) return result;
        }
    }

    public VmEvent RunLimited(long budget)
    {
        if (Halted) return new(VmState.Halted);
        for (long step = 0; step < budget; step++)
        {
            long instruction = Read(ip), opcode = instruction % 100;
            if (instruction < 0) throw new InvalidOperationException("Negative Intcode instruction");
            switch (opcode)
            {
                case 99: Halted = true; return new(VmState.Halted);
                case 1:
                case 2:
                case 7:
                case 8:
                    long a = Value(instruction, 1), b = Value(instruction, 2), target = Address(instruction, 3, true);
                    Write(target, opcode switch { 1 => a + b, 2 => a * b, 7 => a < b ? 1 : 0, _ => a == b ? 1 : 0 });
                    ip += 4;
                    break;
                case 3:
                    target = Address(instruction, 1, true);
                    if (Inputs.Count == 0) return new(VmState.Blocked);
                    Write(target, Inputs.Dequeue());
                    ip += 2;
                    break;
                case 4:
                    long value = Value(instruction, 1);
                    ip += 2;
                    return new(VmState.Output, value);
                case 5:
                case 6:
                    a = Value(instruction, 1); b = Value(instruction, 2);
                    if ((a != 0) == (opcode == 5))
                    {
                        if (b < 0) throw new InvalidOperationException("Negative Intcode jump");
                        ip = b;
                    }
                    else ip += 3;
                    break;
                case 9: relativeBase += Value(instruction, 1); ip += 2; break;
                default: throw new InvalidOperationException($"Invalid Intcode opcode {opcode}");
            }
        }
        return new(VmState.Running);
    }

    public static long[] Execute(IEnumerable<long> program, IEnumerable<long> inputs)
    {
        var vm = new IntcodeVm(program);
        foreach (long value in inputs) vm.Inputs.Enqueue(value);
        var outputs = new List<long>();
        while (true)
        {
            var result = vm.Run();
            if (result.State == VmState.Output) outputs.Add(result.Value);
            else if (result.State == VmState.Halted) return outputs.ToArray();
            else throw new InvalidOperationException("Intcode requested more input");
        }
    }

    public static void SelfTest()
    {
        var compare = Parse("3,21,1008,21,8,20,1005,20,22,107,8,21,20,1006,20,31,1106,0,36,98,0,0,1002,21,125,20,4,20,1105,1,46,104,999,1105,1,46,1101,1000,1,20,4,20,1105,1,46,98,99");
        foreach (var (input, expected) in new (long, long)[] { (7, 999), (8, 1000), (9, 1001) })
            Debug.Assert(Execute(compare, [input]).SequenceEqual([expected]));
        var queued = new IntcodeVm([3, 0, 3, 1, 4, 0, 4, 1, 99]);
        queued.Inputs.Enqueue(42); queued.Inputs.Enqueue(9);
        var copied = queued.Copy();
        Debug.Assert(queued.Run() == new VmEvent(VmState.Output, 42));
        Debug.Assert(copied.Run() == new VmEvent(VmState.Output, 42));
        Debug.Assert(queued.Run() == new VmEvent(VmState.Output, 9));
        Debug.Assert(copied.Run() == new VmEvent(VmState.Output, 9));
        var quine = Parse("109,1,204,-1,1001,100,1,100,1008,100,16,101,1006,101,0,99");
        Debug.Assert(Execute(quine, []).SequenceEqual(quine));
        Debug.Assert(Execute(Parse("1102,34915192,34915192,7,4,7,99,0"), [])[0] == 1219070632396864);
        var vm = new IntcodeVm(Parse("109,1000000000,203,7,204,7,99"));
        Debug.Assert(vm.Run().State == VmState.Blocked);
        var branch = vm.Copy();
        vm.Inputs.Enqueue(42); branch.Inputs.Enqueue(9);
        Debug.Assert(vm.Run() == new VmEvent(VmState.Output, 42));
        Debug.Assert(branch.Run() == new VmEvent(VmState.Output, 9));
        Debug.Assert(vm.Run().State == VmState.Halted && vm.Run().State == VmState.Halted);
        Debug.Assert(Execute([4, 1000000000, 99], [])[0] == 0);
        Debug.Assert(new IntcodeVm([1105, 1, 0]).RunLimited(10).State == VmState.Running);
        foreach (long[] bad in new long[][] { [42], [103, 0, 99], [109, -1, 204, 0, 99], [1105, 1, -1] })
        {
            bool rejected = false;
            try { new IntcodeVm(bad).Run(); } catch (InvalidOperationException) { rejected = true; }
            Debug.Assert(rejected);
        }
    }
}
