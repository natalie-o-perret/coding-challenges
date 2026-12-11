open System
open System.IO

let solve (source: string) part2 =
    let grid = source.Replace("\r", "").TrimEnd('\n').Split('\n')
    let h, w = grid.Length, grid[0].Length

    if
        w = 0
        || (grid
            |> Array.exists (fun r -> r.Length <> w || (r |> Seq.exists (fun c -> not (".#^".Contains c)))))
    then
        failwith "Invalid grid"

    let starts =
        [ for y in 0 .. h - 1 do
              for x in 0 .. w - 1 do
                  if grid[y][x] = '^' then
                      yield x, y ]

    if starts.Length <> 1 then
        failwith "Expected one guard"

    let walk block =
        let mutable x = fst starts.Head
        let mutable y = snd starts.Head
        let mutable d = 0
        let seen = Collections.Generic.HashSet<int * int * int>()
        let visited = Collections.Generic.HashSet<int * int>()
        let directions = [| 0, -1; 1, 0; 0, 1; -1, 0 |]
        let mutable loop = false

        while x >= 0 && x < w && y >= 0 && y < h && not loop do
            if not (seen.Add(x, y, d)) then
                loop <- true
            else
                visited.Add(x, y) |> ignore
                let dx, dy = directions[d]
                let nx, ny = x + dx, y + dy

                if
                    block = Some(nx, ny)
                    || (nx >= 0 && nx < w && ny >= 0 && ny < h && grid[ny][nx] = '#')
                then
                    d <- (d + 1) % 4
                else
                    x <- nx
                    y <- ny

        loop, visited

    let loop, visited = walk None

    if not part2 then
        bigint visited.Count
    else
        [ for y in 0 .. h - 1 do
              for x in 0 .. w - 1 do
                  if
                      grid[y][x] = '.'
                      && (if visited.Contains(x, y) then
                              fst (walk (Some(x, y)))
                          else
                              loop)
                  then
                      yield 1I ]
        |> List.sum

assert (solve "......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n" false = 8I)
assert (solve "......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n" true = 2I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt") false)
