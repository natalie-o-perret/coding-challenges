open System
open System.IO

let recipesAfter count =
    if count < 0 then
        invalidArg "count" "Negative recipe count"

    let limit = Checked.(+) count 10
    let scores = ResizeArray<byte>([ 3uy; 7uy ])
    let mutable a = 0
    let mutable b = 1

    while scores.Count < limit do
        let total = int scores[a] + int scores[b]

        if total >= 10 then
            scores.Add 1uy

        scores.Add(byte (total % 10))
        a <- (a + int scores[a] + 1) % scores.Count
        b <- (b + int scores[b] + 1) % scores.Count

    [| for i in count .. count + 9 -> char (int scores[i] + int '0') |] |> String

let solve (source: string) =
    let text = source.Trim()

    if text.Length = 0 || Seq.exists (fun c -> c < '0' || c > '9') text then
        invalidArg "source" "Expected digits"

    recipesAfter (int text)

assert (recipesAfter 0 = "3710101245")
assert (recipesAfter 9 = "5158916779")
assert (recipesAfter 5 = "0124515891")
assert (recipesAfter 2018 = "5941429882")
File.ReadAllText("../input.txt") |> solve |> printfn "F#: %s"
