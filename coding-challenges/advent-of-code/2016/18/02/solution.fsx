open System.IO
open System.Numerics

let solve (source: string) rows =
    let text = source.Trim()

    if text.Length = 0 || rows < 0 then
        invalidArg "source" "Invalid row"

    let mutable row = 0I

    for c in text do
        if c <> '.' && c <> '^' then
            invalidArg "source" "Invalid tile"

        row <- (row <<< 1) + (if c = '^' then 1I else 0I)

    let mask = (1I <<< text.Length) - 1I
    let mutable safe = 0L

    for _ in 1..rows do
        safe <- safe + int64 text.Length - int64 (BigInteger.PopCount row)
        row <- ((row <<< 1) ^^^ (row >>> 1)) &&& mask

    safe

assert (solve ".^^.^.^^^^" 10 = 38L)
assert (solve "^" 2 = 1L)
assert (solve ("^" + String.replicate 63 "." + "^") 2 = 126L)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt") 400000)
