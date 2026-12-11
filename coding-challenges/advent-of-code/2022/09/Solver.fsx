module Day09

let solve (input: string) part =
    let rope = Array.create (if part = 1 then 2 else 10) (0, 0)
    let visited = System.Collections.Generic.HashSet<int * int>()
    visited.Add(0, 0) |> ignore

    for line in input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries) do
        let dx, dy =
            match line[0] with
            | 'U' -> 0, 1
            | 'D' -> 0, -1
            | 'L' -> -1, 0
            | 'R' -> 1, 0
            | _ -> failwith "Invalid direction"

        let steps = int line[2..]

        if steps < 0 then
            failwith "Negative steps"

        for _ in 1..steps do
            let x, y = rope[0]
            rope[0] <- x + dx, y + dy

            for i in 1 .. rope.Length - 1 do
                let x, y = rope[i]
                let a, b = rope[i - 1]

                if max (abs (a - x)) (abs (b - y)) > 1 then
                    rope[i] <- x + sign (a - x), y + sign (b - y)

            visited.Add rope[rope.Length - 1] |> ignore

    visited.Count
