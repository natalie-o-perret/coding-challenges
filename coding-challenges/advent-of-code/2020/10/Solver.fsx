open System

let solve (source: string) part =
    let a =
        source.Trim().Split('\n')
        |> Array.map (fun s ->
            let s = s.TrimEnd('\r')

            if s = "" || not (Seq.forall Char.IsAsciiDigit s) then
                invalidArg "source" "Invalid adapter"

            bigint.Parse s)
        |> Array.sort

    if a[0] <= 0I || (a |> Array.pairwise |> Array.exists (fun (x, y) -> x = y)) then
        invalidArg "source" "Duplicate or non-positive adapter"

    let chain = Array.concat [ [| 0I |]; a; [| a[a.Length - 1] + 3I |] ]
    let gaps = chain |> Array.pairwise |> Array.map (fun (x, y) -> y - x)

    if Array.exists ((<) 3I) gaps then
        invalidArg "source" "Disconnected adapters"

    if part = 1 then
        bigint (Array.filter ((=) 1I) gaps |> Array.length)
        * bigint (Array.filter ((=) 3I) gaps |> Array.length)
    else
        let ways = System.Collections.Generic.Dictionary<bigint, bigint>()
        ways[0I] <- 1I

        for n in chain[1..] do
            ways[n] <-
                [ 1I; 2I; 3I ]
                |> List.sumBy (fun d ->
                    match ways.TryGetValue(n - d) with
                    | true, v -> v
                    | _ -> 0I)

        ways[chain[chain.Length - 1]]

let sample = "16\n10\n15\n5\n1\n11\n7\n19\n6\n12\n4"
assert (solve sample 1 = 35I)
assert (solve sample 2 = 8I)
assert (solve "3" 2 = 1I)
