open System
open System.IO

let solve steps stuck (source: string) =
    let rows =
        source.TrimEnd('\r', '\n').Split('\n')
        |> Array.map (fun line -> line.TrimEnd('\r'))

    let height, width = rows.Length, rows.[0].Length

    if
        steps < 0
        || width = 0
        || Array.exists
            (fun (row: string) -> row.Length <> width || Seq.exists (fun c -> c <> '#' && c <> '.') row)
            rows
    then
        failwith "Invalid grid or step count"

    let corner x y =
        (x = 0 || x = width - 1) && (y = 0 || y = height - 1)

    let mutable lights =
        Array.init height (fun y -> Array.init width (fun x -> rows.[y].[x] = '#' || (stuck && corner x y)))

    for _ in 1..steps do
        let next =
            Array.init height (fun y ->
                Array.init width (fun x ->
                    let mutable neighbours = 0

                    for dy in -1 .. 1 do
                        for dx in -1 .. 1 do
                            let nx, ny = x + dx, y + dy

                            if
                                (dx <> 0 || dy <> 0)
                                && nx >= 0
                                && nx < width
                                && ny >= 0
                                && ny < height
                                && lights.[ny].[nx]
                            then
                                neighbours <- neighbours + 1

                    (stuck && corner x y) || neighbours = 3 || (neighbours = 2 && lights.[y].[x])))

        lights <- next

    lights |> Array.sumBy (Array.sumBy (fun on -> if on then 1 else 0))

let sample = ".#.#.#\n...##.\n#....#\n..#...\n#.#..#\n####.."
assert (solve 4 false sample = 4)
assert (solve 5 true sample = 17)
assert (solve 100 false "...\n...\n..." = 0)
assert (solve 100 true "...\n...\n..." = 4)
assert (solve 0 true "...\n...\n..." = 4)
assert (solve 1 false "###\n..." = 2)
assert (solve 1 false "###" = 1)
assert (solve 100 true "." = 1)
assert (solve 100 true "..." = 2)
assert (solve 100 true ".\n.\n." = 2)
assert (solve 1 false "#" = 0)

for invalid in [ ""; "..\n."; ".x"; " ." ] do
    let rejected =
        try
            solve 1 false invalid |> ignore
            false
        with _ ->
            true

    assert rejected

File.ReadAllText "../input.txt" |> solve 100 false |> printfn "F#: %d"
