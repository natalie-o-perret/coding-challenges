open System
open System.IO

let solve (n: bigint) =
    if n < 1I then
        invalidArg "n" "Expected positive elf count"

    let mutable p = 1I
    let mutable q = 1I

    while p * 2I <= n do
        p <- p * 2I

    while q * 3I <= n do
        q <- q * 3I

    2I * (n - p) + 1I,
    (if n = q then n
     elif n <= 2I * q then n - q
     else 2I * n - 3I * q)

assert (solve 5I = (3I, 2I))
assert (solve 1I = (1I, 1I))
printfn "F#: %A" (File.ReadAllText("../input.txt").Trim() |> bigint.Parse |> solve |> snd)
