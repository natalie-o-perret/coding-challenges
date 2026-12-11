open System
open System.IO

let solve (source: string) part2 =
    let sections = source.Replace("\r", "").Trim().Split("\n\n")

    if sections.Length <> 2 then
        failwith "Expected rules and updates"

    let edges =
        sections[0].Split('\n')
        |> Array.map (fun l ->
            match l.Split('|') |> Array.map int with
            | [| a; b |] -> a, b
            | _ -> failwith "Invalid rule")

    let mutable total = 0I

    for line in sections[1].Split('\n') do
        let row = line.Split(',') |> Array.map int |> Array.toList

        if row.Length % 2 <> 1 || (Set.ofList row).Count <> row.Length then
            failwith "Invalid update"

        let valid =
            edges
            |> Array.forall (fun (a, b) ->
                not (List.contains a row && List.contains b row)
                || List.findIndex ((=) a) row < List.findIndex ((=) b) row)

        if valid && not part2 then
            total <- total + bigint row[row.Length / 2]

        if not valid && part2 then
            let rec order pending result =
                match pending with
                | [] -> List.rev result
                | _ ->
                    match
                        pending
                        |> List.tryFind (fun v ->
                            edges |> Array.forall (fun (a, b) -> b <> v || not (List.contains a pending)))
                    with
                    | None -> failwith "Cyclic induced rules"
                    | Some v -> order (List.filter ((<>) v) pending) (v :: result)

            let ordered = order row []
            total <- total + bigint ordered[row.Length / 2]

    total

assert (solve "1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n" false = 2I)
assert (solve "1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n" true = 4I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt") false)
