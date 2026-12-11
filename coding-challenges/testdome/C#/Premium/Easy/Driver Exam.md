Implement the `ExecuteExercise` method by doing the following:

- Call `exercise.Start()` at the start of the method.
- Call `exercise.Execute()` if `Start()` does not fail.
- If `Start()` or `Execute()` fail, an exception will be thrown. If that is the case, then call `exercise.MarkNegativePoints()` (the exception should not propagate).
- Call `exercise.End()` at the end in any case.

```csharp
using System;

public class DriverExam
{
    public static void ExecuteExercise(IExercise exercise)
    {
        throw new InvalidOperationException("Waiting to be implemented.");
    }
}

public interface IExercise
{
    void Start();
    void Execute();
    void MarkNegativePoints();
    void End();
}

public class Exercise : IExercise
{
    public void Start() { Console.WriteLine("Start"); }
    public void Execute() { Console.WriteLine("Execute"); }
    public void MarkNegativePoints() { Console.WriteLine("MarkNegativePoints"); }
    public void End() { Console.WriteLine("End"); }
}

public class Program
{
    public static void Main(string[] args)
    {
        DriverExam.ExecuteExercise(new Exercise());
    }
}
```

<details><summary>Answer</summary>

```csharp
public class DriverExam
{
    public static void ExecuteExercise(IExercise exercise)
    {
        try
        {
            exercise.Start();
            exercise.Execute();
        }
        catch (Exception e)
        {
            exercise.MarkNegativePoints();
        }
        finally
        {
            exercise.End();
        }
    }
}

public interface IExercise
{
    void Start();
    void Execute();
    void MarkNegativePoints();
    void End();
}

public class Exercise : IExercise
{
    public void Start() { Console.WriteLine("Start"); }
    public void Execute() { Console.WriteLine("Execute"); }
    public void MarkNegativePoints() { Console.WriteLine("MarkNegativePoints"); }
    public void End() { Console.WriteLine("End"); }
}

public class Program
{
    public static void Main(string[] args)
    {
        DriverExam.ExecuteExercise(new Exercise());
    }
}
``` 

</details>
