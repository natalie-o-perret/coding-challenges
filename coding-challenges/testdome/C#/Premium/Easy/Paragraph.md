An insurance company has decided to change the format of its policy numbers from `XXX-YY-ZZZZ` to `XXX/ZZZZ/YY` (where `X`, `Y` and `Z` each represent the digits `0-9`). 

Write a method that re-formats all policy numbers in a well-formatted paragraph (`'-'` may appear elsewhere in the text).

For example, `ChangeFormat("Please quote your policy number: 112-39-8552.")` should return `"Please quote your policy number: 112/8552/39."`.

```csharp
using System;

public class Paragraph
{
    public static string ChangeFormat(string paragraph)
    {
        throw new InvalidOperationException("Waiting to be implemented.");
    }

    public static void Main(string[] args)
    {
        Console.WriteLine(ChangeFormat("Please quote your policy number: 112-39-8552."));
    }
}
```

<details><summary>Answer</summary>

``` csharp
using System;
using System.Text.RegularExpressions;

public class Paragraph
{
    public static string ChangeFormat(string paragraph)
    {
        const string pattern = @"((?<XXX>\d{3}))-(?<YY>\d{2})-(?<ZZZZ>\d{4})";
        const string replacement = "${XXX}/${ZZZZ}/${YY}";
        return Regex.Replace(paragraph, pattern, replacement, RegexOptions.Compiled);
    }

    public static void Main(string[] args)
    {
        Console.WriteLine(ChangeFormat("Please quote your policy number: 112-39-8552."));
    }
}
```

</details>
