module Solver

open System

let bridges (source: string) =
    let components =
        source.Split('\n', StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun line ->
            match line.Trim().Split('/') |> Array.map int with
            | [| a; b |] when a >= 0 && b >= 0 -> a, b
            | _ -> failwith "Invalid component")

    let used = Array.create components.Length false

    let rec visit port =
        let mutable strongest = 0
        let mutable longest = (0, 0)

        for i in 0 .. components.Length - 1 do
            let a, b = components[i]

            if not used[i] && (a = port || b = port) then
                used[i] <- true
                let strength, (length, longStrength) = visit (if a = port then b else a)
                used[i] <- false
                let weight = Checked.(+) a b
                strongest <- max strongest (Checked.(+) weight strength)
                longest <- max longest (length + 1, Checked.(+) weight longStrength)

        strongest, longest

    let strongest, (_, longest) = visit 0
    strongest, longest
