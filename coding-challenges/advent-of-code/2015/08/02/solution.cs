using System;
using System.IO;
using System.Linq;

int EncodingOverhead(string literal) => 2 + literal.Count(c => c == '"' || c == '\\');

void Check(bool condition)
{
    if (!condition)
        throw new Exception("Assertion failed");
}

Check(new[] { "\"\"", "\"abc\"", "\"aaa\\\"aaa\"", "\"\\x27\"" }.Sum(EncodingOverhead) == 19);
Check(EncodingOverhead("\"\\\\\"") == 6);
Check(EncodingOverhead("\"e\u0301🙂\"") == 4);
Check(EncodingOverhead("") == 2);

Console.WriteLine($"C#: {File.ReadAllLines("../input.txt").Sum(EncodingOverhead)}");
