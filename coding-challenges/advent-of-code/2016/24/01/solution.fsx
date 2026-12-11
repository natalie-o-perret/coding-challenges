open System
open System.IO
open System.Collections.Generic

let shortestRoute (text: string) returnHome =
    let grid =
        text.TrimEnd('\r', '\n').Split('\n') |> Array.map (fun row -> row.TrimEnd('\r'))

    if
        grid.Length = 0
        || grid[0].Length = 0
        || Array.exists (fun (row: string) -> row.Length <> grid[0].Length) grid
    then
        failwith "Expected a rectangular maze"

    let points = SortedDictionary<char, int * int>()

    for y in 0 .. grid.Length - 1 do
        for x in 0 .. grid[y].Length - 1 do
            let cell = grid[y][x]

            if cell >= '0' && cell <= '9' then
                if not (points.TryAdd(cell, (x, y))) then
                    failwith "Duplicate numbered location"
            elif cell <> '#' && cell <> '.' then
                failwith "Invalid maze cell"

    if not (points.ContainsKey '0') then
        failwith "Missing start"

    let locations = points.Values |> Seq.toArray
    let n = locations.Length
    let distances = Array2D.zeroCreate<int> n n

    for start in 0 .. n - 1 do
        let visited = Dictionary<int * int, int>()
        visited.Add(locations[start], 0)
        let queue = Queue<int * int>()
        queue.Enqueue locations[start]

        while queue.Count > 0 do
            let x, y = queue.Dequeue()

            for nx, ny in [ x - 1, y; x + 1, y; x, y - 1; x, y + 1 ] do
                if
                    nx >= 0
                    && ny >= 0
                    && nx < grid[0].Length
                    && ny < grid.Length
                    && grid[ny][nx] <> '#'
                    && visited.TryAdd((nx, ny), Checked.(+) visited.[(x, y)] 1)
                then
                    queue.Enqueue(nx, ny)

        for target in 0 .. n - 1 do
            match visited.TryGetValue locations[target] with
            | true, distance -> distances[start, target] <- distance
            | _ -> failwith "Unreachable numbered location"

    let full = 1 <<< n
    let dp = Array.init full (fun _ -> Array.create n Int32.MaxValue)
    dp[1][0] <- 0

    for mask in 1 .. full - 1 do
        for last in 0 .. n - 1 do
            if dp[mask][last] <> Int32.MaxValue then
                for target in 0 .. n - 1 do
                    if mask &&& (1 <<< target) = 0 then
                        let next = mask ||| (1 <<< target)
                        let cost = Checked.(+) dp.[mask].[last] distances.[last, target]
                        dp.[next].[target] <- min dp.[next].[target] cost

    [ for last in 0 .. n - 1 do
          if dp[full - 1][last] <> Int32.MaxValue then
              yield Checked.(+) dp.[full - 1].[last] (if returnHome then distances.[last, 0] else 0) ]
    |> List.min

let sample = "###########\n#0.1.....2#\n#.#######.#\n#4.......3#\n###########"
assert (shortestRoute sample false = 14)
assert (shortestRoute sample true = 20)
assert (shortestRoute "0.2" false = 2)
assert (shortestRoute "0" true = 0)
printfn "F#: %d" (shortestRoute (File.ReadAllText "../input.txt") false)
