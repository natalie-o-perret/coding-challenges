using System;
using System.IO;
using System.Linq;
using System.Numerics;

static int Register(string name) =>
    name switch
    {
        "a" => 0,
        "b" => 1,
        _ => throw new ArgumentException("Invalid register"),
    };

static (BigInteger A, BigInteger B) Execute(string source, int initialA = 0)
{
    var program = source
        .Split('\n')
        .Where(line => !string.IsNullOrWhiteSpace(line))
        .Select(line =>
        {
            var parts = line.Replace(",", " ")
                .Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
            return parts switch
            {
                ["hlf" or "tpl" or "inc", var r] => new Instruction(parts[0], Register(r), 0),
                ["jmp", var offset] => new Instruction("jmp", 0, long.Parse(offset)),
                ["jie" or "jio", var r, var offset] => new Instruction(
                    parts[0],
                    Register(r),
                    long.Parse(offset)
                ),
                _ => throw new ArgumentException("Invalid instruction"),
            };
        })
        .ToArray();
    if (initialA < 0)
        throw new ArgumentException("Negative register");
    BigInteger[] registers = [initialA, 0];
    long ip = 0;
    while (ip >= 0 && ip < program.Length)
    {
        var instruction = program[ip];
        int r = instruction.Register;
        long step = 1;
        switch (instruction.Op)
        {
            case "hlf":
                registers[r] /= 2;
                break;
            case "tpl":
                registers[r] *= 3;
                break;
            case "inc":
                registers[r]++;
                break;
            case "jmp":
                step = instruction.Offset;
                break;
            case "jie" when registers[r].IsEven:
                step = instruction.Offset;
                break;
            case "jio" when registers[r].IsOne:
                step = instruction.Offset;
                break;
        }
        ip = checked(ip + step);
    }
    return (registers[0], registers[1]);
}

if (
    Execute("inc a\njio a, +2\ntpl a\ninc a\n") != (new BigInteger(2), BigInteger.Zero)
    || Execute("inc a\ntpl a\ninc a\nhlf a\njio a, +2\njmp -2\ninc b\n")
        != (BigInteger.One, BigInteger.One)
    || Execute("jie a, +2\ninc b\ninc b\n") != (BigInteger.Zero, BigInteger.One)
    || Execute("jie a, +2\ninc b\ninc b\n", 1) != (BigInteger.One, new BigInteger(2))
    || Execute("jmp -1\ninc b\n") != (BigInteger.Zero, BigInteger.Zero)
    || Execute("jio a, +2\ninc b\ninc b\n").B != 2
    || Execute("jio a, +2\ninc b\ninc b\n", 1).B != 1
)
    throw new Exception("Interpreter tests failed");
Console.WriteLine($"C#: {Execute(File.ReadAllText("../input.txt"), 1).B}");

record Instruction(string Op, int Register, long Offset);
