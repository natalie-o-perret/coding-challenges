Write a function that converts a permissions symbolic notation into its octal notation.

The string consists of 3 blocks of 3 characters each. The returned number will have three digits, one for each block. Each digit is the sum of all permissions present in the block:

| Character | Value |
| --------- | ----- | 	
| `r` 	    | `4`   |
| `w` 	    | `2`   |
| `x` 	    | `1`   |
| `-` 	    | `0`   |

For example `rwxr-x-w-` is decoded as:

| Block | Value           |
| ----- | --------------- | 	
| `rwx` | `4 + 2 + 1 = 7` |
| `r-x` | `4 + 0 + 1 = 5` |
| `-w-` | `0 + 2 + 0 = 2` |

So the returned number would be `752`.

```csharp
using System;

public class ReadWriteExecute
{
    public static int SymbolicToOctal(string permString)
    {
        throw new NotImplementedException("Waiting to be implemented.");
    }

    public static void Main(string[] args)
    {
        // Should write 752
        Console.WriteLine(ReadWriteExecute.SymbolicToOctal("rwxr-x-w-"));
    }
}
```


<details><summary>Answer</summary>

```csharp
using System;
using System.Linq;
using System.Collections.Generic;

public static class CharExtensions
{
    public static int ToOctal(this char value)
    {
        switch (char.ToLowerInvariant(value))
        {
            case 'r': return 4;
            case 'w': return 2;
            case 'x': return 1;
            case '-': return 0;
            default: throw new ArgumentOutOfRangeException(nameof(value), "Value must be: r, w, x or -");
        }
    }
}

public static class EnumerableExtensions
{
    public static IEnumerable<IEnumerable<TSource>> Batch<TSource>(this IEnumerable<TSource> source, int size)
    {
        TSource[] bucket = null;
        var count = 0;

        foreach (var item in source)
        {
            if (bucket == null)
                bucket = new TSource[size];

            bucket[count++] = item;
            if (count != size)
            {
                continue;
            }

            yield return bucket;

            bucket = null;
            count = 0;
        }

        if (bucket != null && count > 0)
        {
            yield return bucket.Take(count);
        }
    }
}

public static class Int32Extensions
{
    public static int Pow(this int x, int y)
    {
        return (int)Math.Pow(x, y);
    }
}

public class ReadWriteExecute
{
    public static int SymbolicToOctal(string permString)
    {
        const int tripleLength = 3;

        if (permString.Length % tripleLength != 0 || 
            permString.Length == 0)
        {
            throw new ArgumentException(paramName: nameof(permString), message: $"Value length must positive and be divisible by {tripleLength}.");
        }

        var tripleCount = permString.Length / tripleLength;

        return permString
            .Batch(tripleLength)
            .Select(triple => triple.Select(c => c.ToOctal()).Sum())
            .Select((value, index) =>
            new 
            {
                Base = value,
                Exponent = tripleCount - (index + 1)
            })
            .Select(value => 10.Pow(value.Exponent) * value.Base)
            .Sum();
    }

    public static void Main(string[] args)
    {
        // Should write 752
        Console.WriteLine(SymbolicToOctal("rwxr-x-w-"));
    }
}
```

</details>
