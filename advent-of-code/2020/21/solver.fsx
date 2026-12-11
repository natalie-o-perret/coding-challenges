open System
open System.Text.RegularExpressions

let solve (source: string) part =
    let foods =
        source.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')
        |> Array.map (fun line ->
            let m =
                Regex.Match(line, @"^([a-z]+(?: [a-z]+)*) \(contains ([a-z]+(?:, [a-z]+)*)\)$")

            if not m.Success then
                failwith "Invalid food"

            let ingredients = m.Groups[1].Value.Split(' ') |> Array.toList
            let allergens = m.Groups[2].Value.Split(", ") |> Array.toList

            if
                Set.count (Set.ofList ingredients) <> ingredients.Length
                || Set.count (Set.ofList allergens) <> allergens.Length
            then
                failwith "Duplicate food entry"

            ingredients, allergens)

    let candidates =
        foods
        |> Array.fold
            (fun candidates (ingredients, allergens) ->
                allergens
                |> List.fold
                    (fun candidates allergen ->
                        let ingredients = Set.ofList ingredients

                        let options =
                            Map.tryFind allergen candidates
                            |> Option.map (Set.intersect ingredients)
                            |> Option.defaultValue ingredients

                        Map.add allergen options candidates)
                    candidates)
            Map.empty

    let rec search mapping used =
        if Map.count mapping = Map.count candidates then
            [ mapping ]
        else
            let allergen, options =
                candidates
                |> Map.toList
                |> List.filter (fun (a, _) -> not (Map.containsKey a mapping))
                |> List.map (fun (a, c) -> a, Set.difference c used)
                |> List.minBy (snd >> Set.count)

            options
            |> Seq.collect (fun i -> search (Map.add allergen i mapping) (Set.add i used))
            |> Seq.truncate 2
            |> Seq.toList

    let solutions = search Map.empty Set.empty

    if solutions.Length <> 1 then
        failwith "Allergen bijection missing or ambiguous"

    let mapping = solutions.Head

    if part = 2 then
        mapping |> Map.toList |> List.map snd |> String.concat ","
    else
        let dangerous = mapping |> Map.toSeq |> Seq.map snd |> Set.ofSeq

        foods
        |> Array.sumBy (fun (ingredients, _) ->
            ingredients
            |> List.filter (fun i -> not (Set.contains i dangerous))
            |> List.length)
        |> string

let check () =
    let text =
        "mxmxvkd kfcds sqjhc nhms (contains dairy, fish)\ntrh fvjkl sbzzf mxmxvkd (contains dairy)\nsqjhc fvjkl (contains soy)\nsqjhc mxmxvkd sbzzf (contains fish)"

    assert (solve text 1 = "5")
    assert (solve text 2 = "mxmxvkd,sqjhc,fvjkl")
