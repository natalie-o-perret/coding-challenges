open System.IO
open System.Text.Json

let rec total (value: JsonElement) =
    match value.ValueKind with
    | JsonValueKind.Number -> value.GetInt64()
    | JsonValueKind.Array ->
        value.EnumerateArray()
        |> Seq.fold (fun sum child -> Checked.(+) sum (total child)) 0L
    | JsonValueKind.Object ->
        if
            value.EnumerateObject()
            |> Seq.exists (fun p -> p.Value.ValueKind = JsonValueKind.String && p.Value.GetString() = "red")
        then
            0L
        else
            value.EnumerateObject()
            |> Seq.fold (fun sum p -> Checked.(+) sum (total p.Value)) 0L
    | _ -> 0L

let solve (source: string) =
    use document = JsonDocument.Parse(source)
    total document.RootElement

assert (solve "{\"a\":[1,{\"b\":\"red\",\"c\":2},3],\"d\":4}" = 8L)
assert (solve "[-1,{\"2\":\"3\",\"x\":4},true,null]" = 3L)
assert (solve "[\"red\",1,5]" = 6L)
assert (solve "{\"red\":5,\"a\":\"6\"}" = 5L)
assert (solve "{\"x\":\"r\\u0065d\",\"n\":9}" = 0L)
assert (solve "{\"a\":{\"x\":\"red\",\"n\":2},\"n\":3}" = 3L)
assert (solve "-7" = -7L)
assert (solve "[]" = 0L)

let rejectsFraction =
    try
        solve "[1.5]" |> ignore
        false
    with :? System.FormatException ->
        true

assert rejectsFraction

File.ReadAllText("../input.txt") |> solve |> printfn "F#: %d"
