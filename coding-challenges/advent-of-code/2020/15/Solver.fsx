open System
open System.Collections.Generic

let solve (source: string) turn =
    if turn < 1 || turn >= Int32.MaxValue then
        invalidArg "turn" "Invalid turn"

    let start =
        source.Trim().Split(',')
        |> Array.map (fun s ->
            if s = "" || not (Seq.forall Char.IsAsciiDigit s) then
                invalidArg "source" "Invalid memory game"

            let n = Int32.Parse s

            if n = Int32.MaxValue then
                invalidArg "source" "Number too large"

            n)

    if turn <= start.Length then
        start[turn - 1]
    else
        let last = Array.zeroCreate<int> turn
        let overflow = Dictionary<int, int>()

        for i in 0 .. start.Length - 2 do
            let n = start[i]
            if n < turn then last[n] <- i + 1 else overflow[n] <- i + 1

        let mutable n = start[start.Length - 1]

        for i in start.Length .. turn - 1 do
            let previous =
                if n < turn then
                    last[n]
                else
                    match overflow.TryGetValue n with
                    | true, v -> v
                    | _ -> 0

            if n < turn then last[n] <- i else overflow[n] <- i
            n <- if previous = 0 then 0 else i - previous

        n

assert (solve "0,3,6" 2020 = 436)
assert (solve "1,3,2" 2020 = 1)
assert (solve "1,2,1" 4 = 2)
assert (solve "99999,0" 3 = 0)
