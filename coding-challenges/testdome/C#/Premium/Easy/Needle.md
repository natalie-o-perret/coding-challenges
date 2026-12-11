Implement the function `Count`, which returns the number of lines from the `Stream` that contains text matching the `string` provided.

For example, when the `string` `needle` is `"there"` and the `Stream` `haystack` contains:

```text
Hello, there!
How are you today?
Yes, you over there.
```

The `Count` function should return `2` (`"Hello, there!"` and `"Yes, you over there."`).

```csharp
using System;
using System.IO;
using System.Text;

public class Needle
{
    public static int Count(string needle, Stream haystack)
    {
        throw new NotImplementedException("Waiting to be implemented.");
    }

    public static void Main(string[] args)
    {
        string message = "Hello, there!\nHow are you today?\nYes, you over there.";
        using (MemoryStream stream = new MemoryStream(Encoding.UTF8.GetBytes(message)))
            Console.WriteLine(Needle.Count("there", stream));
    }
}
```

<details><summary>Answer</summary>

```csharp
using System;
using System.IO;
using System.Text;

public class Needle
{
    public static int Count(string needle, Stream haystack)
    {
        using (var streamReader = new StreamReader(haystack))
        {
            var count = 0;

            while (true)
            {
                var line = streamReader.ReadLine();
                if (line == null)
                {
                    break;
                }

                if (line.Contains(needle))
                {
                    count++;
                }
            }

            return count;
        }
    }

    public static void Main(string[] args)
    {
        const string message = "Hello, there!\nHow are you today?\nYes, you over there.";
        using (var stream = new MemoryStream(Encoding.UTF8.GetBytes(message)))
        {
            Console.WriteLine(Count("o", stream));
        }
    }
}
```
</details>
