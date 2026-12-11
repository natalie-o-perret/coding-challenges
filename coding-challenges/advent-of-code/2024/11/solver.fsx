open System
open System.Numerics
open System.Collections.Generic

let solve (source: string) steps =
    let fields = source.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)

    if
        fields.Length = 0
        || fields
           |> Array.exists (fun text -> text |> Seq.exists (fun c -> c < '0' || c > '9'))
    then
        invalidArg "source" "Invalid stones"

    let memo = Dictionary<bigint * int, bigint>()

    let rec stones (v: bigint) n =
        if n = 0 then
            1I
        else
            match memo.TryGetValue((v, n)) with
            | true, answer -> answer
            | _ ->
                let text = v.ToString()

                let answer =
                    if v = 0I then
                        stones 1I (n - 1)
                    elif text.Length % 2 = 0 then
                        let half = text.Length / 2

                        stones (BigInteger.Parse(text[.. half - 1])) (n - 1)
                        + stones (BigInteger.Parse(text[half..])) (n - 1)
                    else
                        stones (v * 2024I) (n - 1)

                memo[(v, n)] <- answer
                answer

    fields |> Array.sumBy (fun text -> stones (BigInteger.Parse text) steps)

assert (solve "125 17" 25 = 55312I)
assert (solve "125 17" 75 = 65601038650482I)
assert (solve "1000" 1 = 2I)
