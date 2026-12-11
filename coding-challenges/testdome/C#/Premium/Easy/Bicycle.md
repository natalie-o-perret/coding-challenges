Modify the field declarations of the `Bicycle` `class` so that:

- The value of the `private` `static` field `wheelCount` cannot be modified after declaration.
- The value of the `private` field owner cannot be modified after it has been initialized in the constructor.

```csharp
using System;

public class Bicycle
{
    private static int wheelCount = 2;
    private string owner;
  
    public Bicycle(string owner)
    {
        this.owner = owner;
    }
}
```

<details><summary>Answer</summary>

``` csharp
using System;

public class Bicycle
{
    private const int wheelCount = 2;
    private readonly string owner;
  
    public Bicycle(string owner)
    {
        this.owner = owner;
    }
}
``` 

</details>
