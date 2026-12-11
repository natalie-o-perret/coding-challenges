open System

let solve (source: string) whole =
    let text = source.Trim()

    if text.Length = 0 || text |> Seq.exists (fun c -> c < '0' || c > '9') then
        invalidArg "source" "Invalid disk map"

    let sizes = text |> Seq.map (fun c -> int c - int '0') |> Seq.toArray

    let disk =
        sizes
        |> Array.mapi (fun i size -> Array.create size (if i % 2 = 0 then i / 2 else -1))
        |> Array.concat

    if whole then
        for id in (sizes.Length - 1) / 2 .. -1 .. 0 do
            let size = sizes[2 * id]

            if size > 0 then
                let start = Array.findIndex ((=) id) disk
                let mutable p = 0
                let mutable moved = false

                while p < start && not moved do
                    if disk[p] <> -1 then
                        p <- p + 1
                    else
                        let mutable finish = p

                        while finish < start && disk[finish] = -1 do
                            finish <- finish + 1

                        if finish - p >= size then
                            for j in 0 .. size - 1 do
                                disk[p + j] <- id
                                disk[start + j] <- -1

                            moved <- true

                        p <- finish
    else
        let mutable left = 0
        let mutable right = disk.Length - 1

        while left < right do
            if disk[left] >= 0 then
                left <- left + 1
            elif disk[right] < 0 then
                right <- right - 1
            else
                disk[left] <- disk[right]
                disk[right] <- -1

    disk
    |> Array.mapi (fun i id -> if id < 0 then 0L else int64 i * int64 id)
    |> Array.sum

assert (solve "2333133121414131402" false = 1928L)
assert (solve "2333133121414131402" true = 2858L)
assert (solve "12023" true = 12L)
assert (solve "0" false = 0L)
