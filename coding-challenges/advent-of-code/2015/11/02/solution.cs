using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;

bool HasTwoPairs(string password)
{
    var pairs = new HashSet<char>();
    for (int i = 0; i + 1 < password.Length; i++)
        if (password[i] == password[i + 1])
        {
            pairs.Add(password[i]);
            i++;
        }
    return pairs.Count >= 2;
}

bool Valid(string password)
{
    bool straight = false;
    for (int i = 0; i + 2 < password.Length; i++)
        straight |= password[i] + 1 == password[i + 1] && password[i + 1] + 1 == password[i + 2];
    return !password.Any(c => "iol".Contains(c)) && straight && HasTwoPairs(password);
}

string Increment(string password)
{
    var letters = password.ToCharArray();
    int i = letters.Length - 1;
    while (i >= 0 && letters[i] == 'z')
        letters[i--] = 'a';
    if (i < 0)
        throw new InvalidOperationException("No next eight-letter password");
    letters[i]++;
    for (i = 0; i < letters.Length; i++)
        if ("iol".Contains(letters[i]))
        {
            letters[i]++;
            Array.Fill(letters, 'a', i + 1, letters.Length - i - 1);
            break;
        }
    return new string(letters);
}

string NextPassword(string password)
{
    if (password.Length != 8 || !password.All(c => c >= 'a' && c <= 'z'))
        throw new ArgumentException("Expected eight lowercase ASCII letters");
    do
    {
        password = Increment(password);
    } while (!Valid(password));
    return password;
}

Debug.Assert(!HasTwoPairs("aaaa"));
Debug.Assert(!Valid("abcaaaaa"));
Debug.Assert(!Valid("hijklmmn"));
Debug.Assert(NextPassword("abcdefgh") == "abcdffaa");
Debug.Assert(NextPassword("abcdffaa") == "abcdffbb");
Debug.Assert(NextPassword("ghijklmn") == "ghjaabcc");

Console.WriteLine($"C#: {NextPassword(NextPassword(File.ReadAllText("../input.txt").Trim()))}");
