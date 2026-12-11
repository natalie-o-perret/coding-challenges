Add property `IEnumerable<string> Students` to `class` `Classroom` that:

- Has a `public` getter
- Has a `private` setter
- Returns `students` that are given through the constructor

```csharp
using System;
using System.Collections.Generic;

public class Classroom
{
    public Classroom(List<string> students)
    {
        throw new NotImplementedException("Waiting to be implemented.");
    }

    /*public static void Main(string[] args)
    {
        List<string> students = new List<string>() { "John", "Ana", "Carol" };
        Classroom classroom = new Classroom(students);

        foreach (string student in classroom.Students)
        {
            Console.WriteLine(student);
        }
    }*/
}
```

<details><summary>Answer</summary>

```csharp
using System;
using System.Collections.Generic;

public class Classroom
{
    public IEnumerable<string> Students { get; private set; }

    public Classroom(List<string> students)
    {
        Students = students;
    }

    /*public static void Main(string[] args)
    {
        List<string> students = new List<string>() { "John", "Ana", "Carol" };
        Classroom classroom = new Classroom(students);

        foreach (string student in classroom.Students)
        {
            Console.WriteLine(student);
        }
    }*/
}
```

</details>
