using System.Globalization;

public static class Vm
{
    readonly record struct Operand(int Register, long Literal)
    {
        public long Get(long[] registers) => Register < 0 ? Literal : registers[Register];
    }
    readonly record struct Instruction(string Op, Operand X, Operand Y);

    static Operand ParseOperand(string token)
    {
        if (token.Length == 1 && token[0] is >= 'a' and <= 'z')
            return new(token[0] - 'a', 0);
        string digits = token.StartsWith('+') || token.StartsWith('-') ? token[1..] : token;
        if (digits.Length == 0 || digits.Any(c => c is < '0' or > '9'))
            throw new ArgumentException("Invalid operand");
        return new(-1, long.Parse(token, CultureInfo.InvariantCulture));
    }

    static Instruction[] Parse(string source) => source.Split('\n')
        .Where(line => !string.IsNullOrWhiteSpace(line)).Select(line =>
        {
            string[] parts = line.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
            string op = parts[0];
            if (op is not ("snd" or "rcv" or "set" or "add" or "sub" or "mul" or "mod" or "jgz" or "jnz"))
                throw new ArgumentException("Invalid instruction");
            bool unary = op is "snd" or "rcv";
            if (parts.Length != (unary ? 2 : 3)) throw new ArgumentException("Invalid instruction arity");
            Operand x = ParseOperand(parts[1]);
            if ((op is "set" or "add" or "sub" or "mul" or "mod") && x.Register < 0)
                throw new ArgumentException("Destination must be a register");
            return new Instruction(op, x, unary ? new(-1, 0) : ParseOperand(parts[2]));
        }).ToArray();

    static long Advance(Instruction ins, long[] registers, long ip)
    {
        long a = ins.X.Get(registers), b = ins.Y.Get(registers), step = 1;
        switch (ins.Op)
        {
            case "set": registers[ins.X.Register] = b; break;
            case "add": registers[ins.X.Register] = a + b; break;
            case "sub": registers[ins.X.Register] = a - b; break;
            case "mul": registers[ins.X.Register] = a * b; break;
            case "mod":
                if (b == 0) throw new ArgumentException("Modulo by zero");
                registers[ins.X.Register] = a == long.MinValue && b == -1 ? 0 : a % b;
                break;
            case "jgz": if (a > 0) step = b; break;
            case "jnz": if (a != 0) step = b; break;
            default: throw new ArgumentException("Unexpected message instruction");
        }
        return ip + step;
    }

    public static long Recover(string source)
    {
        Instruction[] program = Parse(source);
        long[] registers = new long[26];
        long ip = 0;
        long? sound = null;
        while (ip >= 0 && ip < program.Length)
        {
            Instruction ins = program[(int)ip];
            if (ins.Op == "snd") { sound = ins.X.Get(registers); ip++; }
            else if (ins.Op == "rcv")
            {
                if (ins.X.Get(registers) != 0) return sound ?? throw new ArgumentException("Recovery before sound");
                ip++;
            }
            else ip = Advance(ins, registers, ip);
        }
        throw new ArgumentException("Program terminated without recovery");
    }

    public static long Duet(string source)
    {
        Instruction[] program = Parse(source);
        if (program.Any(ins => ins.Op == "rcv" && ins.X.Register < 0))
            throw new ArgumentException("Receive destination must be a register");
        long[][] registers = [new long[26], new long[26]];
        registers[1]['p' - 'a'] = 1;
        Queue<long>[] queues = [new(), new()];
        long[] ips = [0, 0], sent = [0, 0];
        while (true)
        {
            bool progress = false;
            for (int p = 0; p < 2; p++)
            {
                long ip = ips[p];
                if (ip < 0 || ip >= program.Length) continue;
                Instruction ins = program[(int)ip];
                if (ins.Op == "rcv")
                {
                    if (!queues[p].TryDequeue(out long message)) continue;
                    registers[p][ins.X.Register] = message;
                    ips[p]++;
                }
                else if (ins.Op == "snd")
                {
                    queues[1 - p].Enqueue(ins.X.Get(registers[p]));
                    sent[p]++;
                    ips[p]++;
                }
                else ips[p] = Advance(ins, registers[p], ip);
                progress = true;
            }
            if (!progress) return sent[1];
        }
    }

    static (long Count, long H) Execute(Instruction[] program, long initial)
    {
        if (program.Any(ins => ins.Op is "snd" or "rcv")) throw new ArgumentException("Message instruction in coprocessor");
        long[] registers = new long[26];
        registers[0] = initial;
        long ip = 0, count = 0;
        while (ip >= 0 && ip < program.Length)
        {
            Instruction ins = program[(int)ip];
            if (ins.Op == "mul") count++;
            ip = Advance(ins, registers, ip);
        }
        return (count, registers['h' - 'a']);
    }

    public static long MulCount(string source) => Execute(Parse(source), 0).Count;

    const string Template = """
set b 0
set c b
jnz a 2
jnz 1 5
mul b 0
sub b 0
set c b
sub c 0
set f 1
set d 2
set e 2
set g d
mul g e
sub g b
jnz g 2
set f 0
sub e -1
set g e
sub g b
jnz g -8
sub d -1
set g d
sub g b
jnz g -13
jnz f 2
sub h -1
set g b
sub g c
jnz g 2
jnz 1 3
sub b 0
jnz 1 -23
""";

    static bool Composite(long n)
    {
        for (long d = 2; d <= n / d; d++) if (n % d == 0) return true;
        return false;
    }

    public static long Coprocessor(string source)
    {
        Instruction[] program = Parse(source), template = Parse(Template);
        int[] varying = [0, 4, 5, 7, 30];
        bool matches = program.Length == template.Length && program.Select((ins, i) =>
            ins.Op == template[i].Op && ins.X == template[i].X &&
            (varying.Contains(i) ? ins.Y.Register < 0 : ins.Y == template[i].Y)).All(x => x);
        // Negation can overflow even when the program exits before the increment.
        if (matches && program[30].Y.Literal != long.MinValue)
        {
            long start = program[0].Y.Literal * program[4].Y.Literal - program[5].Y.Literal;
            long end = start - program[7].Y.Literal, step = -program[30].Y.Literal;
            // The full template and terminating bounds prove the factor-loop rewrite.
            if (start >= 3 && end >= start && step > 0 && (end - start) % step == 0)
            {
                long count = 0;
                for (long n = start; ; n += step)
                {
                    if (Composite(n)) count++;
                    if (n == end) return count;
                }
            }
        }
        return Execute(program, 1).H;
    }
}
