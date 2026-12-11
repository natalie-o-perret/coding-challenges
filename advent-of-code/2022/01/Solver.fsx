module Day01

let solve (input: string) part =
    input.Replace("\r", "").Trim().Split("\n\n")
    |> Array.map (fun g -> g.Split('\n') |> Array.sumBy int64)
    |> Array.sortDescending
    |> Array.truncate (if part = 1 then 1 else 3)
    |> Array.sum
