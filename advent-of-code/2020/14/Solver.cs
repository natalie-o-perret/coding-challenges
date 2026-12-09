using System;
using System.Collections.Generic;
using System.Linq;
using System.Numerics;
using System.Text.RegularExpressions;

public static class Solver
{
    public static BigInteger Solve(string source, int part)
    {
        string mask = "";
        var memory = new Dictionary<ulong, ulong>();
        var writes = new List<(ulong fixedBits, ulong bits, ulong value)>();
        foreach (var line in source.Trim().Replace("\r\n", "\n").Split('\n'))
        {
            if (Regex.IsMatch(line, "^mask = [X01]{36}$"))
            {
                mask = line[7..];
                continue;
            }
            var m = Regex.Match(line, @"^mem\[([0-9]+)\] = ([0-9]+)$");
            if (!m.Success || mask == "")
                throw new ArgumentException("Invalid docking instruction");
            ulong address = ulong.Parse(m.Groups[1].Value),
                value = ulong.Parse(m.Groups[2].Value);
            if (address >= 1UL << 36 || value >= 1UL << 36)
                throw new ArgumentException("Value exceeds 36 bits");
            ulong ones = 0,
                fixedBits = 0,
                keep = 0;
            foreach (char c in mask)
            {
                ones = (ones << 1) | (c == '1' ? 1UL : 0);
                fixedBits = (fixedBits << 1) | (c != 'X' ? 1UL : 0);
                keep = (keep << 1) | (c != '0' ? 1UL : 0);
            }
            if (part == 1)
                memory[address] = (value & keep) | ones;
            else
                writes.Add((fixedBits, (address | ones) & fixedBits, value));
        }
        if (mask == "")
            throw new ArgumentException("Missing mask");
        if (part == 1)
            return memory.Values.Aggregate(BigInteger.Zero, (n, v) => n + v);
        BigInteger Volume(ulong f) => BigInteger.One << (36 - BitOperations.PopCount(f));
        var covered = new Dictionary<(ulong, ulong), BigInteger>();
        BigInteger total = 0;
        foreach (var (fixedBits, bits, value) in writes.AsEnumerable().Reverse())
        {
            var size = Volume(fixedBits);
            var updates = new Dictionary<(ulong, ulong), BigInteger> { { (fixedBits, bits), 1 } };
            foreach (var (cube, sign) in covered)
            {
                var (f, b) = cube;
                if (((bits ^ b) & fixedBits & f) != 0)
                    continue;
                var intersection = (fixedBits | f, bits | b);
                size -= sign * Volume(intersection.Item1);
                updates[intersection] = updates.GetValueOrDefault(intersection) - sign;
            }
            total += value * size;
            foreach (var (cube, sign) in updates)
            {
                var n = covered.GetValueOrDefault(cube) + sign;
                if (n == 0)
                    covered.Remove(cube);
                else
                    covered[cube] = n;
            }
        }
        return total;
    }

    public static void Check()
    {
        if (
            Solve(
                "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXX1XXXX0X\nmem[8] = 11\nmem[7] = 101\nmem[8] = 0",
                1
            ) != 165
            || Solve(
                "mask = 000000000000000000000000000000X1001X\nmem[42] = 100\nmask = 00000000000000000000000000000000X0XX\nmem[26] = 1",
                2
            ) != 208
            || Solve("mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX\nmem[0] = 2", 2) != 137438953472
        )
            throw new Exception("Assertion failed");
    }
}
