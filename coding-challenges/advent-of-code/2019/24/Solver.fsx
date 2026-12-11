module Day

open System
open System.Collections.Generic

let parse (text: string) =
    let rows = text.Trim().Replace("\r", "").Split('\n')

    if
        rows.Length <> 5
        || rows
           |> Array.exists (fun r -> r.Length <> 5 || r |> Seq.exists (fun c -> c <> '.' && c <> '#'))
    then
        failwith "Expected a 5 by 5 bug grid"

    rows
    |> Array.mapi (fun y r -> r |> Seq.mapi (fun x c -> if c = '#' then 1 <<< (5 * y + x) else 0) |> Seq.sum)
    |> Array.sum

let neighbours i recursive =
    seq {
        let x, y = i % 5, i / 5

        for dx, dy in [ 1, 0; -1, 0; 0, 1; 0, -1 ] do
            let nx, ny = x + dx, y + dy

            if recursive && nx = 2 && ny = 2 then
                for k in 0..4 do
                    yield
                        1,
                        (if dx = 1 then k * 5
                         elif dx = -1 then k * 5 + 4
                         elif dy = 1 then k
                         else 20 + k)
            elif recursive && (nx < 0 || nx > 4 || ny < 0 || ny > 4) then
                yield
                    -1,
                    (if nx < 0 then 11
                     elif nx > 4 then 13
                     elif ny < 0 then 7
                     else 17)
            elif nx >= 0 && nx < 5 && ny >= 0 && ny < 5 then
                yield 0, ny * 5 + nx
    }

let step (levels: Map<int, int>) recursive =
    let get l =
        Map.tryFind l levels |> Option.defaultValue 0

    let keys =
        if levels.IsEmpty then
            [ 0 ]
        else
            levels |> Map.keys |> Seq.toList

    let extra = if recursive then 1 else 0

    [ for l in (List.min keys - extra) .. (List.max keys + extra) do
          let mutable mask = 0

          for i in 0..24 do
              if not recursive || i <> 12 then
                  let n =
                      neighbours i recursive |> Seq.sumBy (fun (d, j) -> (get (l + d) >>> j) &&& 1)

                  if n = 1 || (n = 2 && (get l &&& (1 <<< i)) = 0) then
                      mask <- mask ||| (1 <<< i)

          if mask <> 0 then
              yield l, mask ]
    |> Map.ofList

let solve text recursive minutes =
    let mutable mask = parse text

    if recursive then
        let mutable levels = Map.ofList [ (0, mask &&& ~~~(1 <<< 12)) ]

        for _ in 1..minutes do
            levels <- step levels true

        levels
        |> Map.values
        |> Seq.sumBy (fun m -> System.Numerics.BitOperations.PopCount(uint32 m) |> int)
    else
        let seen = HashSet<int>()

        while seen.Add mask do
            mask <- step (Map.ofList [ (0, mask) ]) false |> Map.tryFind 0 |> Option.defaultValue 0

        mask

let checks () =
    let sample = "....#\n#..#.\n#..##\n..#..\n#...."
    assert (solve sample false 200 = 2129920)
    assert (solve sample true 10 = 99)
    assert (solve ".....\n.....\n..#..\n.....\n....." true 0 = 0)

let answer text part2 = solve text part2 200
