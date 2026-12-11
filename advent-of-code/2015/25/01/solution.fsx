open System
open System.IO
open System.Numerics
open System.Text.RegularExpressions

let parse (text: string) =
    let pair = Regex.Match(text, @"\A\s*([0-9]+)\s+([0-9]+)\s*\z")

    let row, column =
        if pair.Success then
            BigInteger.Parse(pair.Groups[1].Value), BigInteger.Parse(pair.Groups[2].Value)
        else
            let labels =
                Regex.Matches(text.ToLowerInvariant(), @"\b(?:row|column)\b")
                |> Seq.map (fun m -> m.Value)
                |> Seq.sort
                |> Seq.toList

            let matches = Regex.Matches(text.ToLowerInvariant(), @"\b(row|column)\s+([0-9]+)\b")

            if labels <> [ "column"; "row" ] || matches.Count <> 2 then
                invalidArg "text" "Expected one row and one column, or two integers"

            let values =
                matches
                |> Seq.map (fun m -> m.Groups[1].Value, BigInteger.Parse(m.Groups[2].Value))
                |> Map.ofSeq

            values["row"], values["column"]

    if row <= 0I || column <= 0I then
        invalidArg "text" "Row and column must be positive"

    row, column

let code (row: bigint) (column: bigint) =
    if row <= 0I || column <= 0I then
        invalidArg "row" "Row and column must be positive"

    let diagonal = row + column - 2I
    let index = diagonal * (diagonal + 1I) / 2I + column - 1I
    20151125I * BigInteger.ModPow(252533I, index, 33554393I) % 33554393I

assert (code 1I 1I = 20151125I)
assert (code 2I 1I = 31916031I)
assert (code 1I 2I = 18749137I)
assert (code 6I 6I = 27995004I)
assert (parse "row 6, column 6" = (6I, 6I))
assert (parse " 2\n1 " = (2I, 1I))
assert (parse "Ignore 17: column 2, row 1." = (1I, 2I))

for invalid in
    [ ""
      "0 1"
      "-1 2"
      "1 2 3"
      "row 1"
      "row -1, column 2"
      "row 1, column 0"
      "row 1, row 2, column 3"
      "row 1x, column 2" ] do
    let rejected =
        try
            parse invalid |> ignore
            false
        with :? ArgumentException ->
            true

    assert rejected

for row, column in [ 0I, 1I; 1I, 0I; -1I, 2I ] do
    let rejected =
        try
            code row column |> ignore
            false
        with :? ArgumentException ->
            true

    assert rejected

let row, column = parse (File.ReadAllText("../input.txt"))
printfn "F#: %O" (code row column)
