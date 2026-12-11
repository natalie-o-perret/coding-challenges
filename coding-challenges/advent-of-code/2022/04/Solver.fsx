module Day04

let solve (input: string) part =
    input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries)
    |> Array.filter (fun l ->
        match l.Split([| '-'; ',' |]) |> Array.map int with
        | [| a; b; c; d |] when a <= b && c <= d ->
            if part = 1 then
                (a <= c && b >= d) || (c <= a && d >= b)
            else
                a <= d && c <= b
        | _ -> failwith "Invalid ranges")
    |> Array.length
