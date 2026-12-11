let valid number part =
    let d = string number

    if d.Length <> 6 || (d |> Seq.pairwise |> Seq.exists (fun (a, b) -> a > b)) then
        false
    else
        let mutable i = 0
        let mutable pair = false

        while i < d.Length do
            let mutable j = i + 1

            while j < d.Length && d[j] = d[i] do
                j <- j + 1

            if (if part = 1 then j - i >= 2 else j - i = 2) then
                pair <- true

            i <- j

        pair

let solve (text: string) part =
    let bounds = text.Trim().Split('-') |> Array.map int

    if
        bounds.Length <> 2
        || bounds[0] < 100000
        || bounds[1] > 999999
        || bounds[0] > bounds[1]
    then
        failwith "invalid range"

    seq { bounds[0] .. bounds[1] }
    |> Seq.filter (fun n -> valid n part)
    |> Seq.length
    |> int64

let check () =
    valid 111111 1
    && not (valid 223450 1)
    && not (valid 123789 1)
    && not (valid 111111 2)
    && valid 112233 2
    && valid 111122 2
    && not (valid 123444 2)
