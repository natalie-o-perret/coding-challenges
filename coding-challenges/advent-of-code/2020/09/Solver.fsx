open System

let solve (source: string) part preamble =
    let a =
        source.Trim().Split('\n')
        |> Array.map (fun s ->
            let s = s.TrimEnd('\r')

            if s = "" || not (Seq.forall Char.IsAsciiDigit s) then
                invalidArg "source" "Invalid number"

            let n = bigint.Parse s

            if n <= 0I then
                invalidArg "source" "Expected positive number"

            n)

    if preamble < 2 || a.Length <= preamble then
        invalidArg "source" "Not enough numbers"

    let invalid =
        [ preamble .. a.Length - 1 ]
        |> List.pick (fun i ->
            let valid =
                [ i - preamble .. i - 1 ]
                |> List.exists (fun j -> [ j + 1 .. i - 1 ] |> List.exists (fun k -> a[j] + a[k] = a[i]))

            if valid then None else Some a[i])

    if part = 1 then
        invalid
    else
        let mutable answer = None

        for start in 0 .. a.Length - 1 do
            if answer.IsNone then
                let mutable total = 0I
                let mutable finish = start

                while finish < a.Length && total < invalid && answer.IsNone do
                    total <- total + a[finish]

                    if total = invalid && finish > start then
                        let span = a[start..finish]
                        answer <- Some(Array.min span + Array.max span)

                    finish <- finish + 1

        answer
        |> Option.defaultWith (fun () -> invalidArg "source" "No contiguous range")

let sample =
    "35\n20\n15\n25\n47\n40\n62\n55\n65\n95\n102\n117\n150\n182\n127\n219\n299\n277\n309\n576"

assert (solve sample 1 5 = 127I)
assert (solve sample 2 5 = 62I)
assert (solve "1\n2\n3\n4\n5\n10" 1 5 = 10I)
