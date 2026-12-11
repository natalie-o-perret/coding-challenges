open System
open System.Collections.Generic

type Rule =
    | Terminal of char
    | Branches of int list list

let solve (source: string) part =
    let sections = source.Replace("\r\n", "\n").Trim().Split("\n\n")

    if sections.Length <> 2 then
        failwith "Expected rules and messages"

    let number (s: string) =
        if s = "" || not (Seq.forall Char.IsAsciiDigit s) then
            failwith "Invalid rule number"

        int s

    let rules = Dictionary<int, Rule>()

    for line in sections[0].Split('\n') do
        let pair = line.Split(": ")

        if pair.Length <> 2 then
            failwith "Invalid rule"

        let body = pair[1]

        let rule =
            if body = "\"a\"" || body = "\"b\"" then
                Terminal body[1]
            else
                let branches =
                    body.Split(" | ")
                    |> Array.map (fun b ->
                        b.Split(' ', StringSplitOptions.RemoveEmptyEntries)
                        |> Array.map number
                        |> Array.toList)
                    |> Array.toList

                if List.exists List.isEmpty branches then
                    failwith "Empty rule"

                Branches branches

        rules.Add(number pair[0], rule)

    if not (rules.ContainsKey 0) then
        failwith "Missing rule zero"

    for rule in rules.Values do
        match rule with
        | Terminal _ -> ()
        | Branches branches ->
            for n in List.concat branches do
                if not (rules.ContainsKey n) then
                    failwith "Undefined rule"

    if part = 2 then
        if rules.ContainsKey 8 then
            if not (rules.ContainsKey 42) then
                failwith "Missing rule 42"

            rules[8] <- Branches [ [ 42 ]; [ 42; 8 ] ]

        if rules.ContainsKey 11 then
            if not (rules.ContainsKey 42 && rules.ContainsKey 31) then
                failwith "Missing recursive dependency"

            rules[11] <- Branches [ [ 42; 31 ]; [ 42; 11; 31 ] ]

    sections[1].Split('\n')
    |> Array.sumBy (fun message ->
        if message = "" || not (Seq.forall (fun c -> c = 'a' || c = 'b') message) then
            failwith "Invalid message"

        let chart = Dictionary<int * int, HashSet<int>>()

        for id in rules.Keys do
            for start in 0 .. message.Length do
                chart[(id, start)] <- HashSet()

        let mutable changed = true

        while changed do
            changed <- false

            for KeyValue(id, rule) in rules do
                for start in 0 .. message.Length - 1 do
                    let ends = HashSet<int>()

                    match rule with
                    | Terminal c ->
                        if message[start] = c then
                            ends.Add(start + 1) |> ignore
                    | Branches branches ->
                        for branch in branches do
                            let mutable positions = Set.singleton start

                            for child in branch do
                                positions <-
                                    positions |> Seq.collect (fun p -> chart[(child, p)] :> seq<int>) |> Set.ofSeq

                            ends.UnionWith positions

                    for finish in ends do
                        if chart[(id, start)].Add finish then
                            changed <- true

        if chart[(0, 0)].Contains message.Length then 1 else 0)
    |> string

let check () =
    assert (solve "0: 1\n1: 1 2 | 2\n2: \"a\"\n\na\naa\naaa\nb" 1 = "3")

    let text =
        "0: 8 11\n8: 42\n11: 42 31\n42: \"a\"\n31: \"b\"\n\naab\naaab\naaaabb\nab"

    assert (solve text 1 = "1")
    assert (solve text 2 = "3")
