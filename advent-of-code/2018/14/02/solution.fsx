open System.IO

let recipesBefore (text: string) =
    if text.Length = 0 || Seq.exists (fun c -> c < '0' || c > '9') text then
        invalidArg "source" "Expected digits"

    let target = text |> Seq.map (fun c -> byte (int c - int '0')) |> Seq.toArray
    let scores = ResizeArray<byte>([ 3uy; 7uy ])

    let rec matchesAt start i =
        i < 0 || (scores[start + i] = target[i] && matchesAt start (i - 1))

    let matches start =
        start >= 0
        && start + target.Length <= scores.Count
        && matchesAt start (target.Length - 1)

    let mutable found =
        if matches 0 then 0
        elif matches 1 then 1
        else -1

    let mutable a = 0
    let mutable b = 1

    while found < 0 do
        let total = int scores[a] + int scores[b]

        if total >= 10 then
            scores.Add 1uy

            if matches (scores.Count - target.Length) then
                found <- scores.Count - target.Length

        if found < 0 then
            scores.Add(byte (total % 10))

            if matches (scores.Count - target.Length) then
                found <- scores.Count - target.Length

        a <- (a + int scores[a] + 1) % scores.Count
        b <- (b + int scores[b] + 1) % scores.Count

    found

let solve (source: string) = recipesBefore (source.Trim())

for text, expected in
    [ "3", 0
      "7", 1
      "37", 0
      "1", 2
      "10", 2
      "51589", 9
      "01245", 5
      "59414", 2018 ] do
    assert (solve text = expected)

File.ReadAllText("../input.txt") |> solve |> printfn "F#: %d"
