open System
open System.IO

let solve (source: string) =
    let profiles =
        source.Replace("\r", "").Trim().Split("\n\n")
        |> Array.map (fun block ->
            let rows = block.Split('\n')

            if
                rows.Length <> 7
                || rows
                   |> Array.exists (fun r -> r.Length <> 5 || r |> Seq.exists (fun c -> c <> '#' && c <> '.'))
            then
                failwith "invalid schematic"

            let isLock = rows[0] = "#####" && rows[6] = "....."
            let isKey = rows[0] = "....." && rows[6] = "#####"

            if not (isLock || isKey) then
                failwith "invalid boundary"

            let heights =
                Array.init 5 (fun x ->
                    let cells = Array.init 7 (fun y -> rows[if isLock then y else 6 - y][x])
                    let height = cells |> Array.takeWhile ((=) '#') |> Array.length

                    if cells[height..] |> Array.contains '#' then
                        failwith "non-contiguous column"

                    height - 1)

            isLock, heights)

    let locks = profiles |> Array.choose (fun (l, p) -> if l then Some p else None)
    let keys = profiles |> Array.choose (fun (l, p) -> if l then None else Some p)

    locks
    |> Array.sumBy (fun l ->
        keys
        |> Array.sumBy (fun k -> if Array.forall2 (fun a b -> a + b <= 5) l k then 1L else 0L))

assert (solve "#####\n.....\n.....\n.....\n.....\n.....\n.....\n\n.....\n.....\n.....\n.....\n.....\n.....\n#####" = 1L)
assert (solve "#####\n#####\n#####\n#####\n#####\n#####\n.....\n\n.....\n.....\n.....\n.....\n.....\n#####\n#####" = 0L)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))
