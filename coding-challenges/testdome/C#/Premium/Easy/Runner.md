A customer complained that the memory usage of the following component constantly increases although the number of resources and tasks remains constant.

Fix the problem without changing the public API of `Resource` and `Runner`.

```csharp
using System;
using System.Collections.Generic;

public class Resource : IDisposable
{
    private List<string> tasks = new List<string>();

    public int Id { get; private set; }

    public IEnumerable<string> Tasks { get { return this.tasks; } }

    public Resource(int id)
    {
        this.Id = id;
    }

    public void PerformTask(string task)
    {
        if (this.tasks == null)
            throw new ObjectDisposedException(this.GetType().Name);

        this.tasks.Add(task);
    }

    public void Dispose()
    {
        this.tasks = null;
    }
}

public class Runner
{
    private readonly Dictionary<int, Resource> resources = new Dictionary<int, Resource>();

    public IEnumerable<Resource> Resources { get { return this.resources.Values; } }

    public Resource AcquireResource(int id)
    {
        Resource w = null;
        if (!this.resources.TryGetValue(id, out w))
        {
            w = new Resource(id);
            this.resources.Add(id, w);
        }

        return w;
    }

    public void ReleaseResource(int id)
    {
        Resource w = null;
        if (!this.resources.TryGetValue(id, out w))
            throw new ArgumentException();

        w.Dispose();
    }

    public static void Main(string[] args)
    {
        var d = new Runner();

        d.AcquireResource(1).PerformTask("Task11");
        d.AcquireResource(2).PerformTask("Task21");
        Console.WriteLine(string.Join(", ", d.AcquireResource(2).Tasks));
        d.ReleaseResource(2);
        d.AcquireResource(1).PerformTask("Task12");
        Console.WriteLine(string.Join(", ", d.AcquireResource(1).Tasks));
        d.ReleaseResource(1);
    }
}
```

<details><summary>Answer</summary>

```csharp
using System;
using System.Collections.Generic;

public class Resource : IDisposable
{
    private List<string> _tasks = new List<string>();

    public int Id { get; private set; }

    public IEnumerable<string> Tasks => _tasks;

    public Resource(int id)
    {
        Id = id;
    }

    public void PerformTask(string task)
    {
        if (_tasks == null)
        {
            throw new ObjectDisposedException(GetType().Name);
        }

        _tasks.Add(task);
    }

    public void Dispose()
    {
        _tasks.Clear();
        _tasks = null;
    }
}

public class Runner
{
    private readonly Dictionary<int, Resource> resources = new Dictionary<int, Resource>();

    public IEnumerable<Resource> Resources => resources.Values;

    public Resource AcquireResource(int id)
    {
        if (!resources.TryGetValue(id, out var resource))
        {
            resource = new Resource(id);
            resources.Add(id, resource);
        }

        return resource;
    }

    public void ReleaseResource(int id)
    {
        if (!resources.TryGetValue(id, out var resource))
        {
            throw new ArgumentException();
        }

        resources.Remove(id);
        resource.Dispose();
    }

    public static void Main(string[] args)
    {
        var runner = new Runner();

        runner.AcquireResource(1).PerformTask("Task11");
        runner.AcquireResource(2).PerformTask("Task21");
        Console.WriteLine(string.Join(", ", runner.AcquireResource(2).Tasks));
        runner.ReleaseResource(2);
        runner.AcquireResource(1).PerformTask("Task12");
        Console.WriteLine(string.Join(", ", runner.AcquireResource(1).Tasks));
        runner.ReleaseResource(1);
    }
}
```

</details>
