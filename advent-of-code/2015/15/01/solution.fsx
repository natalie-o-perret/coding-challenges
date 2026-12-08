open System.IO
open System.Text.RegularExpressions

let parse (source: string) =
    source.Split('\n')
    |> Array.filter (System.String.IsNullOrWhiteSpace >> not)
    |> Array.map (fun line ->
        let m =
            Regex.Match(
                line.Trim(),
                @"^\S+: capacity (-?\d+), durability (-?\d+), flavor (-?\d+), texture (-?\d+), calories (-?\d+)$"
            )

        if not m.Success then
            failwith "Invalid ingredient"

        [| for i in 1..5 -> int64 m.Groups.[i].Value |])

let bestScore (ingredients: int64 array array) requireCalories =
    if
        Array.isEmpty ingredients
        || Array.exists (fun ingredient -> Array.length ingredient <> 5) ingredients
    then
        invalidArg "ingredients" "Invalid ingredients"

    let rec search index remaining totals =
        let add amount =
            Array.map2 (fun total value -> total + int64 amount * value) totals ingredients.[index]

        if index = ingredients.Length - 1 then
            let totals = add remaining

            if requireCalories && totals.[4] <> 500L then
                0L
            else
                totals.[0..3] |> Array.fold (fun score total -> score * max 0L total) 1L
        else
            seq { 0..remaining }
            |> Seq.map (fun amount -> search (index + 1) (remaining - amount) (add amount))
            |> Seq.max

    search 0 100 (Array.zeroCreate 5)

let sample =
    parse
        "Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8\nCinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3"

assert (bestScore sample false = 62842880L)
assert (bestScore sample true = 57600000L)

for constrained in [ false; true ] do
    assert (bestScore [| [| -1L; -1L; -1L; -1L; 5L |]; [| 1L; 1L; 1L; 1L; 5L |] |] constrained = 100000000L)
    assert (bestScore (Array.create 3 [| 1L; 1L; 1L; 1L; 5L |]) constrained = 100000000L)
    assert (bestScore [| [| -1L; -1L; 1L; 1L; 5L |] |] constrained = 0L)

assert (bestScore [| [| 1L; 1L; 1L; 1L; 4L |] |] true = 0L)
assert (bestScore [| [| 1L; 1L; 1L; 1L; 4L |] |] false = 100000000L)

let rejected =
    try
        bestScore [||] false |> ignore
        false
    with :? System.ArgumentException ->
        true

assert rejected

File.ReadAllText("../input.txt")
|> parse
|> fun ingredients -> bestScore ingredients false |> printfn "F#: %d"
