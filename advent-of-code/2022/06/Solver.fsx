module Day06

let solve (input: string) part =
    let size = if part = 1 then 4 else 14
    let text = input.Trim()

    seq { size .. text.Length }
    |> Seq.find (fun i -> text[i - size .. i - 1] |> Set.ofSeq |> Set.count = size)
