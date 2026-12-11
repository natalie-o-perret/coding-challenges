Write a function that takes an array of 3D vectors and returns the shortest one. 

Each vector is represented with an array that contains 3 elements (x, y and z). If multiple vectors have the same length, the function should return any one of them.

To determine the length of a vector, use the formula: (x<sup>2</sup> + y<sup>2</sup> + z<sup>2</sup>)<sup>0.5</sup>.

For example, for the following array of 3D vectors:

```csharp
int[][] vectors = 
{
    new int[] { 1, 1, 1 },
    new int[] { 2, 2, 2 },
    new int[] { 3, 3, 3 }
};
```

`FindShortest` should return the first vector (array `{ 1, 1, 1 }`) because it is the shortest.

```csharp
using System;

public static class Vectors
{
    public static int[] FindShortest(int[][] vectors)
    {
        throw new NotImplementedException("Waiting to be implemented.");
    }

    public static void Main(string[] args)
    {
        int[][] vectors = 
        {
            new int[] { 1, 1, 1 },
            new int[] { 2, 2, 2 },
            new int[] { 3, 3, 3 }
        };

        int[] shortest = Vectors.FindShortest(vectors);
        // Expected output: x: 1, y: 1, z: 1
        Console.WriteLine(String.Format("x: {0}, y: {1}, z: {2}", shortest[0], shortest[1], shortest[2]));
    }
}
```

<details><summary>Answer</summary>

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public static class EnumerableExtensions
{
    public static TSource MinBy<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> selector, IComparer<TKey> comparer = null)
    {
        if (source == null)
        {
            throw new ArgumentNullException(nameof(source));
        }

        if (selector == null)
        {
            throw new ArgumentNullException(nameof(selector));
        }

        comparer = comparer ?? Comparer<TKey>.Default;

        using (var sourceIterator = source.GetEnumerator())
        {
            if (!sourceIterator.MoveNext())
            {
                throw new InvalidOperationException("Sequence contains no elements");
            }

            var min = sourceIterator.Current;
            var minKey = selector(min);

            while (sourceIterator.MoveNext())
            {
                var candidate = sourceIterator.Current;
                var candidateProjected = selector(candidate);
                if (comparer.Compare(candidateProjected, minKey) < 0)
                {
                    min = candidate;
                    minKey = candidateProjected;
                }
            }

            return min;
        }
    }
}


public static class Int32Extensions
{
    public static int Pow(this int x, int y)
    {
        return (int) Math.Pow(x, y);
    }

    public static int Square(this int x)
    {
        return x.Pow(2);
    }

    public static double Sqrt(this int x)
    {
        return Math.Sqrt(x);
    }
}

public static class Point3DExtensions
{
    public static double GetDistance(this Point3D a, Point3D b)
    {
        return ((a.X - b.X).Square() + 
                (a.Y - b.Y).Square() + 
                (a.Z - b.Z).Square()) 
            .Sqrt();
    }

    public static double GetDistance(this Point3D a)
    {
        return a.GetDistance(Point3D.Empty);
    }
}

public struct Point3D
{
    public int X { get; set; }
    public int Y { get; set; }
    public int Z { get; set; }

    public static Point3D Empty = new Point3D
    {
        X = 0,
        Y = 0,
        Z = 0
    };

    public static Point3D FromVector(int[] vector)
    {
        return new Point3D
        {
            X = vector[0],
            Y = vector[1],
            Z = vector[2]
        };
    }
}

public static class Vectors
{
    public static int[] FindShortest(int[][] vectors)
    {
        return vectors
            .Where(vector => vector != null && vector.Length == 3)
            .Select(vector => new
            {
                Vector = vector,
                Distance = Point3D.FromVector(vector).GetDistance()
            })
            .MinBy(x => x.Distance)
            .Vector;
    }

    public static void Main(string[] args)
    {
        int[][] vectors = 
        {
            new int[] { 1, 1, 1 },
            new int[] { 2, 2, 2 },
            new int[] { 3, 3, 3 }
        };

        var shortest = Vectors.FindShortest(vectors);
        // Expected output: x: 1, y: 1, z: 1
        Console.WriteLine(String.Format("x: {0}, y: {1}, z: {2}", shortest[0], shortest[1], shortest[2]));
    }
}
``` 

</details>
