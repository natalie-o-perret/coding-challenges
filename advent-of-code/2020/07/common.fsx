open System.Collections.Generic
open System.Text.RegularExpressions

let solve (text: string) part =
    let rules = Dictionary<string, (string * bigint) list>()

    for line in text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n') do
        let m = Regex.Match(line, "^([a-z]+ [a-z]+) bags contain (.+)\\.$")

        if not m.Success || rules.ContainsKey m.Groups[1].Value then
            failwith "invalid or duplicate bag rule"

        let children =
            if m.Groups[2].Value = "no other bags" then
                []
            else
                m.Groups[2].Value.Split(", ")
                |> Array.map (fun item ->
                    let c = Regex.Match(item, "^([1-9][0-9]*) ([a-z]+ [a-z]+) bags?$")

                    if not c.Success then
                        failwith "invalid contained bag"

                    c.Groups[2].Value, bigint.Parse c.Groups[1].Value)
                |> Array.toList

        rules.Add(m.Groups[1].Value, children)

    if not (rules.ContainsKey "shiny gold") then
        failwith "missing shiny gold rule"

    let memo, active = Dictionary<string, bigint>(), HashSet<string>()

    let rec visit colour =
        if memo.ContainsKey colour then
            memo[colour]
        else
            if not (active.Add colour) then
                failwith "cyclic rules"

            if not (rules.ContainsKey colour) then
                failwith "undefined colour"

            let children = rules[colour] |> List.map (fun (c, n) -> c, n, visit c)

            let value =
                if part = 2 then
                    children |> List.sumBy (fun (_, n, v) -> n * (1I + v))
                elif children |> List.exists (fun (c, _, v) -> c = "shiny gold" || v <> 0I) then
                    1I
                else
                    0I

            active.Remove colour |> ignore
            memo.Add(colour, value)
            value

    for colour in rules.Keys do
        visit colour |> ignore

    if part = 2 then
        memo["shiny gold"]
    else
        memo
        |> Seq.sumBy (fun pair -> if pair.Key = "shiny gold" then 0I else pair.Value)
