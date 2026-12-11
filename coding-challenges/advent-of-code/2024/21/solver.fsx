module Solver

open System
let commands = "A^v<>"

let pad (rows: string array) =
    [| for y in 0 .. rows.Length - 1 do
           for x in 0 .. rows.[y].Length - 1 do
               if rows.[y].[x] <> ' ' then
                   yield rows.[y].[x], x, y |]

let costs (keys: (char * int * int) array) (lower: Map<char * char, int64>) =
    let inf = Int64.MaxValue / 4L

    [ for source in 0 .. keys.Length - 1 do
          let a, _, _ = keys.[source]
          let d = Array.create (keys.Length * 5) inf
          let used = Array.create d.Length false
          d.[source * 5] <- 0L

          for _ in 1 .. d.Length do
              let state =
                  [ 0 .. d.Length - 1 ]
                  |> List.filter (fun i -> not used.[i])
                  |> List.minBy (fun i -> d.[i])

              used.[state] <- true
              let p, last = state / 5, state % 5
              let _, x, y = keys.[p]

              for c, dx, dy in [ '^', 0, -1; 'v', 0, 1; '<', -1, 0; '>', 1, 0 ] do
                  match keys |> Array.tryFindIndex (fun (_, u, v) -> u = x + dx && v = y + dy) with
                  | Some q ->
                      let v = q * 5 + commands.IndexOf(c)
                      d.[v] <- min d.[v] (d.[state] + lower.[commands.[last], c])
                  | None -> ()

          for target in 0 .. keys.Length - 1 do
              let b, _, _ = keys.[target]

              yield
                  (a, b),
                  ([ 0..4 ]
                   |> List.map (fun k -> d.[target * 5 + k] + lower.[commands.[k], 'A'])
                   |> List.min) ]
    |> Map.ofList

let solve (text: string) depth =
    let mutable lower =
        [ for a in commands do
              for b in commands do
                  yield (a, b), 1L ]
        |> Map.ofList

    for _ in 1..depth do
        lower <- costs (pad [| " ^A"; "<v>" |]) lower

    let numeric = costs (pad [| "789"; "456"; "123"; " 0A" |]) lower

    text.Trim().Replace("\r", "").Split('\n')
    |> Array.sumBy (fun code ->
        if
            code.Length < 2
            || not (code.EndsWith('A'))
            || (code.[.. code.Length - 2] |> Seq.exists (fun c -> c < '0' || c > '9'))
        then
            failwith "Invalid code"

        let mutable previous = 'A'
        let mutable n = 0L

        for c in code do
            n <- Checked.(+) n numeric.[previous, c]
            previous <- c

        Checked.(*) n (Int64.Parse(code.[.. code.Length - 2])))
