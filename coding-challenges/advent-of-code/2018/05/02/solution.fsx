open System
open System.IO

let solve (source: string) =
    let polymer = source.Trim()

    if not (Seq.forall Char.IsAsciiLetter polymer) then
        failwith "Expected ASCII letters"

    [ 'a' .. 'z' ]
    |> List.map (fun skip ->
        let stack = Collections.Generic.Stack<char>()

        for c in polymer do
            if Char.ToLowerInvariant c <> skip then
                if stack.Count > 0 && (int (stack.Peek()) ^^^ int c) = 32 then
                    stack.Pop() |> ignore
                else
                    stack.Push c

        stack.Count)
    |> List.min

assert (solve "dabAcCaCBAcCcaDA" = 4)
assert (solve "abBA" = 0)
assert (solve "aabAAB" = 0)
File.ReadAllText "../input.txt" |> solve |> printfn "F#: %d"
