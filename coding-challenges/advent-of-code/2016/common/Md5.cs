using System.Security.Cryptography;
using System.Text;

namespace Aoc2016;

public static class Hashing
{
    public static string Md5(string text) =>
        Convert.ToHexStringLower(MD5.HashData(Encoding.UTF8.GetBytes(text)));
}
