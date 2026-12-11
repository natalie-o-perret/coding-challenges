open System
open System.IO

let solve (source: string) =
    let stack = Collections.Generic.Stack<char>()

    for c in source.Trim() do
        if not (Char.IsAsciiLetter c) then
            failwith "Expected ASCII letters"

        if stack.Count > 0 && (int (stack.Peek()) ^^^ int c) = 32 then
            stack.Pop() |> ignore
        else
            stack.Push c

    stack.Count

assert (solve "dabAcCaCBAcCcaDA" = 10)
assert (solve "abBA" = 0)
assert (solve "aabAAB" = 6)
File.ReadAllText "../input.txt" |> solve |> printfn "F#: %d"
