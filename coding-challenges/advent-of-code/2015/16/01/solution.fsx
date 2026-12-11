open System
open System.IO
open System.Text.RegularExpressions

let target =
    Map.ofList
        [ "children", 3
          "cats", 7
          "samoyeds", 2
          "pomeranians", 3
          "akitas", 0
          "vizslas", 0
          "goldfish", 5
          "trees", 3
          "cars", 2
          "perfumes", 1 ]

let solve ranged (source: string) =
    let matches = ResizeArray<int>()

    for line in source.Split('\n') |> Array.map _.Trim() |> Array.filter ((<>) "") do
        let m = Regex.Match(line, @"^Sue ([0-9]+): (.+)$")

        if not m.Success then
            failwith "Invalid Sue"

        let seen = System.Collections.Generic.HashSet<string>()
        let mutable matchesSue = true

        for field in m.Groups.[2].Value.Split(", ") do
            let p = Regex.Match(field, @"^([a-z]+): ([0-9]+)$")

            if not p.Success then
                failwith "Invalid property"

            let key = p.Groups.[1].Value

            if not (Map.containsKey key target) || not (seen.Add key) then
                failwith "Invalid property"

            let value, expected = int p.Groups.[2].Value, target.[key]

            let valid =
                if ranged && (key = "cats" || key = "trees") then
                    value > expected
                elif ranged && (key = "pomeranians" || key = "goldfish") then
                    value < expected
                else
                    value = expected

            matchesSue <- matchesSue && valid

        if matchesSue then
            matches.Add(int m.Groups.[1].Value)

    if matches.Count <> 1 then
        failwith "Expected exactly one matching Sue"

    matches.[0]

let sample =
    "Sue 1: cats: 7, trees: 3, pomeranians: 3\nSue 2: cats: 8, trees: 4, pomeranians: 2"

assert (solve false sample = 1)
assert (solve true sample = 2)
assert (solve false "Sue 9: cars: 2" = 9)

for invalid in [ ""; "Sue 1: cats: 0"; "Sue 1: unknown: 0"; "Sue 1: cars: 2\nSue 2: cars: 2" ] do
    let rejected =
        try
            solve false invalid |> ignore
            false
        with _ ->
            true

    assert rejected

File.ReadAllText "../input.txt" |> solve false |> printfn "F#: %d"
