open System.IO
open System.Collections.Generic

let neighbours (x, y) =
    [ for dy in -1 .. 1 do
          for dx in -1 .. 1 do
              if dx <> 0 || dy <> 0 then
                  yield x + dx, y + dy ]

let accessibleRolls (source: string) repeat =
    let rows =
        source.TrimEnd('\r', '\n').Split('\n')
        |> Array.map (fun row -> row.TrimEnd('\r'))

    if
        rows[0].Length = 0
        || rows
           |> Array.exists (fun row ->
               row.Length <> rows[0].Length
               || row |> Seq.exists (fun c -> c <> '.' && c <> '@'))
    then
        failwith "Expected a nonempty rectangular grid of . and @"

    let rolls = HashSet<int * int>()

    for y in 0 .. rows.Length - 1 do
        for x in 0 .. rows[y].Length - 1 do
            if rows[y][x] = '@' then
                rolls.Add(x, y) |> ignore

    let accessible point =
        neighbours point |> List.filter rolls.Contains |> List.length < 4

    let initial = rolls |> Seq.filter accessible |> Seq.toArray

    if not repeat then
        initial.Length
    else
        let pending = Stack<int * int>(initial)
        let mutable removed = 0

        while pending.Count > 0 do
            let point = pending.Pop()

            if rolls.Remove point then
                removed <- removed + 1

                for near in neighbours point do
                    if rolls.Contains near && accessible near then
                        pending.Push near

        removed

assert (accessibleRolls "@@@\n@@@\n@@@" false = 4)
assert (accessibleRolls "@@@\n@@@\n@@@" true = 9)
assert (accessibleRolls "@@@@\n@@@@\n@@@@\n@@@@" true = 4)
assert (accessibleRolls "@..\n.@.\n..@" true = 3)
assert (accessibleRolls "." true = 0)
assert (accessibleRolls "@" false = 1)
printfn "F#: %d" (accessibleRolls (File.ReadAllText "../input.txt") false)
