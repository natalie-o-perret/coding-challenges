Implement the `Validate` function, which accepts a username and returns true if it's acceptable and `false` if it's not.

A `username` is valid if it satisfies the following rules:

- The `username` must be at least `6` characters long and not exceed `16` characters.
- The `username` must contain only letters, numbers and optionally one hyphen (`-`).
- The `username` must start with a letter, and must not end with a hyphen.

For example, `validate("Mike Standish");` would return false because it contains a space.

```csharp
using System;

public class Username
{
    public static bool Validate(string username)
    {
        throw new NotImplementedException("Waiting to be implemented.");
    }
    
    public static void Main(string[] args)
    {
        Console.WriteLine(Validate("Mike-Standish")); // Valid username
        Console.WriteLine(Validate("Mike Standish")); // Invalid username
    }
}
```

<details><summary>Answer</summary>

``` csharp
using System;
using System.Linq;

public static class ComparableExtensions
{
    public static bool IsStrictlyLowerThan<TComparable>(this TComparable comparable, TComparable value)
        where TComparable : IComparable<TComparable>
        {
            return comparable.CompareTo(value) < 0;
        }

    public static bool IsStrictlyGreaterThan<TComparable>(this TComparable comparable, TComparable value)
        where TComparable : IComparable<TComparable>
        {
            return comparable.CompareTo(value) > 0;
        }

    public static bool IsStrictlyNotBetween<TComparable>(this TComparable comparable, TComparable lowerBound, TComparable upperBound)
        where TComparable : IComparable<TComparable>
        {
            if (lowerBound.IsStrictlyGreaterThan(upperBound))
            {
                throw new ArgumentOutOfRangeException(nameof(lowerBound) + nameof(upperBound));                
            }

            return comparable.IsStrictlyLowerThan(lowerBound) || comparable.IsStrictlyGreaterThan(upperBound);
        }
}

public static class CharExtensions
{
    public static bool IsLetterOrDigit(this char c)
    {
        return char.IsLetterOrDigit(c);
    }

    public static bool IsLetter(this char c)
    {
        return char.IsLetter(c);
    }

    public static bool IsHyphen(this char c)
    {
        return c == '-';
    }
}

public class Username
{
    public static bool Validate(string username)
    {
        if (username.Length.IsStrictlyNotBetween(6, 16))
        {
            return false;
        }

        if (!username.First().IsLetter() || username.Last().IsHyphen())
        {
            return false;
        }

        var hyphenCount = 0;

        for (var i = 1; i < username.Length - 1; i++)
        {
            if (username[i].IsLetterOrDigit())
            {
                continue;
            }
            if (username[i].IsHyphen())
            {
                hyphenCount++;
                if (hyphenCount > 1)
                {
                    return false;
                }
            }
            else
            {
                return false;
            }
        }

        return true;
    }

    public static void Main(string[] args)
    {
        Console.WriteLine(Validate("Mike-Standish")); // Valid username
        Console.WriteLine(Validate("Mike Standish")); // Invalid username
    }
}
``` 

</details>
