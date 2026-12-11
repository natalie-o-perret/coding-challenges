The code works correctly for the given example, but users have complained that it doesn't work for some of their cases.

The method must `throw` `ArgumentException` for every illegal argument value or combination. The expected arguments are two arrays with the same length.

For example, `WeightedAverage.Mean` called with numbers `{3, 6}` and weights `{4, 2}` should return the weighted mean `(3 * 4 + 6 * 2) / (4 + 2) = 4.0`. 

Fix the bugs.

```csharp
using System;
using System.Collections.Generic;

public class WeightedAverage
{
    public static double Mean(IList<int> numbers, IList<int> weights)
    {
        int total = 0;
        int totalWeights = 0;
        for (int i = 0; i < numbers.Count; i++)
        {
            total += numbers[i] * weights[i];
            totalWeights += weights[i];
        }

        return total / totalWeights;
    }

    public static void Main(string[] args)
    {
        int[] values = new int[] { 3, 6 };
        int[] weights = new int[] { 4, 2 };

        Console.WriteLine(WeightedAverage.Mean(values, weights));
    }
}
```

<details><summary>Answer</summary>

``` csharp
using System;
using System.Collections.Generic;

public class WeightedAverage
{
    public static double Mean(IList<int> numbers, IList<int> weights)
    {
        if (numbers == null)
        {
            throw new ArgumentException(nameof(numbers));
        }

        if (weights == null)
        {
            throw new ArgumentException(nameof(weights));    
        }

        if (numbers.Count != weights.Count)
        {
            throw new ArgumentException(nameof(numbers) + nameof(weights));
        }

        var total = 0L;
        var totalWeights = 0L;
        
        for (var i = 0; i < numbers.Count; i++)
        {
            total += numbers[i] * weights[i];
            totalWeights += weights[i];
        }

        return (double)total / totalWeights;
    }

    public static void Main(string[] args)
    {
        var values = new[] { 3, 6 };
        var weights = new[] { 4, 2 };

        Console.WriteLine(Mean(values, weights));
    }
}
``` 

</details>
