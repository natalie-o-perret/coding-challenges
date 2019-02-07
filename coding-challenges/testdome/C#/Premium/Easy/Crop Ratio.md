The `CropRatio` object can be used to calculate what proportion of a farm's harvest is a specific crop.

For example:

```csharp
CropRatio cropRatio = new CropRatio();
cropRatio.Add("Wheat", 4);
cropRatio.Add("Wheat", 5);
cropRatio.Add("Rice", 1);
```

Running `cropRatio.Proportion("Wheat")` should return `0.9`.

Fix the bugs.

```csharp
using System;
using System.Collections.Generic;

public class CropRatio
{
    private int totalWeight;
    private Dictionary<string, int> crops = new Dictionary<string, int>();

    public void Add(string name, int cropWeight)
    {
        int currentCropWeight;
        crops.TryGetValue(name, out currentCropWeight);

        if (currentCropWeight == 0)
            crops[name] = currentCropWeight;

        currentCropWeight += cropWeight;
        totalWeight++;
    }

    public double Proportion(string name)
    {
        return crops[name] / totalWeight;
    }

    public static void Main(string[] args)
    {
        CropRatio cropRatio = new CropRatio();

        cropRatio.Add("Wheat", 4);
        cropRatio.Add("Wheat", 5);
        cropRatio.Add("Rice", 1);

        Console.WriteLine("Ratio of wheat: {0}", cropRatio.Proportion("Wheat"));
    }
}
```

<details><summary>Answer</summary>

``` csharp
using System;
using System.Collections.Generic;

public class CropRatio
{
    private int _totalWeight;
    private readonly Dictionary<string, int> _crops = new Dictionary<string, int>();

    public void Add(string name, int cropWeight)
    {
        _crops.TryGetValue(name, out var currentCropWeight);

        if (currentCropWeight == 0)
        {
            _crops[name] = currentCropWeight;
        }

        _crops[name] += cropWeight;
        _totalWeight += cropWeight;
    }

    public double Proportion(string name)
    {
        return _crops.ContainsKey(name) ? 
            (double) _crops[name] / _totalWeight : 
            0;
    }

    public static void Main(string[] args)
    {
        var cropRatio = new CropRatio();

        cropRatio.Add("Wheat", 4);
        cropRatio.Add("Wheat", 5);
        cropRatio.Add("Rice", 1);

        Console.WriteLine("Ratio of wheat: {0}", cropRatio.Proportion("Wheat"));
    }
}
``` 

</details>
