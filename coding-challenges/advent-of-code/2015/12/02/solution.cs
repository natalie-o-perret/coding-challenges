using System;
using System.Diagnostics;
using System.IO;
using System.Text.Json;

long Total(JsonElement value)
{
    long sum = 0;
    switch (value.ValueKind)
    {
        case JsonValueKind.Number:
            return value.GetInt64();
        case JsonValueKind.Array:
            foreach (var child in value.EnumerateArray())
                sum = checked(sum + Total(child));
            break;
        case JsonValueKind.Object:
            foreach (var property in value.EnumerateObject())
                if (
                    property.Value.ValueKind == JsonValueKind.String
                    && property.Value.GetString() == "red"
                )
                    return 0;
            foreach (var property in value.EnumerateObject())
                sum = checked(sum + Total(property.Value));
            break;
    }
    return sum;
}

long Solve(string source)
{
    using var document = JsonDocument.Parse(source);
    return Total(document.RootElement);
}

Debug.Assert(Solve("{\"a\":[1,{\"b\":\"red\",\"c\":2},3],\"d\":4}") == 8);
Debug.Assert(Solve("[-1,{\"2\":\"3\",\"x\":4},true,null]") == 3);
Debug.Assert(Solve("[\"red\",1,5]") == 6);
Debug.Assert(Solve("{\"red\":5,\"a\":\"6\"}") == 5);
Debug.Assert(Solve("{\"x\":\"r\\u0065d\",\"n\":9}") == 0);
Debug.Assert(Solve("{\"a\":{\"x\":\"red\",\"n\":2},\"n\":3}") == 3);
Debug.Assert(Solve("-7") == -7);
Debug.Assert(Solve("[]") == 0);
bool rejectsFraction = false;
try
{
    Solve("[1.5]");
}
catch (FormatException)
{
    rejectsFraction = true;
}
Debug.Assert(rejectsFraction);

Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
