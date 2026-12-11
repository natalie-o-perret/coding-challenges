using System;
using System.Linq;

public static class Solver
{
    public static string Solve(string source, int part)
    {
        var words = source.Split((char[])null, StringSplitOptions.RemoveEmptyEntries);
        if (words.Length != 2 || words.Any(s => !s.All(char.IsAsciiDigit))) throw new FormatException("Expected two public keys");
        var keys = words.Select(long.Parse).ToArray(); if (keys.Any(n => n <= 0 || n >= 20201227)) throw new FormatException("Public key out of range");
        long value = 1, encryption = 1;
        for (int loop = 0; loop < 20201227; loop++) { if (value == keys[0]) return encryption.ToString(); value = value * 7 % 20201227; encryption = encryption * keys[1] % 20201227; }
        throw new FormatException("Public key outside subject subgroup");
    }
    public static void Check() { if (Solve("5764801\n17807724", 1) != "14897079" || Solve("1\n7", 1) != "1" || Solve("7\n49", 1) != "49") throw new Exception("Self-check failed"); }
}
