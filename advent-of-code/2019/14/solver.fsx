module Solver

open System
open System.Collections.Generic
open System.Text.RegularExpressions

let parse (text: string) =
    let chemical term =
        let m = Regex.Match(term, @"^\s*([1-9]\d*) ([A-Z]+)\s*$")

        if not m.Success then
            failwith "Invalid chemical"

        m.Groups.[2].Value, bigint.Parse m.Groups.[1].Value

    let reactions = Dictionary<string, bigint * (string * bigint) array>()

    for line in text.Split('\n') |> Array.filter (String.IsNullOrWhiteSpace >> not) do
        let sides = line.Trim().Split(" => ")

        if sides.Length <> 2 then
            failwith "Invalid reaction"

        let name, amount = chemical sides.[1]

        if name = "ORE" || reactions.ContainsKey name then
            failwith "Duplicate reaction or ORE output"

        reactions.Add(name, (amount, sides.[0].Split(", ") |> Array.map chemical))

    let done' = HashSet<string>()

    let rec visit active name =
        if name <> "ORE" && not (done'.Contains name) then
            if Set.contains name active || not (reactions.ContainsKey name) then
                failwith "Cyclic or missing reaction"

            let _, inputs = reactions.[name]

            for ingredient, _ in inputs do
                visit (Set.add name active) ingredient

            done'.Add name |> ignore

    visit Set.empty "FUEL"
    reactions

let ore (reactions: Dictionary<string, bigint * (string * bigint) array>) fuel =
    if fuel < 0I then
        invalidArg "fuel" "Negative fuel"

    let surplus = Dictionary<string, bigint>()

    let rec need name amount =
        if name = "ORE" then
            amount
        else
            let available =
                match surplus.TryGetValue name with
                | true, n -> n
                | _ -> 0I

            let used = min amount available
            let amount = amount - used
            let batch, inputs = reactions.[name]
            let batches = (amount + batch - 1I) / batch
            surplus.[name] <- available - used + batches * batch - amount

            inputs
            |> Array.sumBy (fun (ingredient, count) -> need ingredient (count * batches))

    need "FUEL" fuel

let maximumFuel reactions budget =
    if budget < 0I then
        invalidArg "budget" "Negative budget"

    let mutable low, high = 0I, 1I

    while ore reactions high <= budget do
        high <- high * 2I

    while low + 1I < high do
        let middle = (low + high) / 2I

        if ore reactions middle <= budget then
            low <- middle
        else
            high <- middle

    low

let solve text part =
    let r = parse text
    string (if part = 1 then ore r 1I else maximumFuel r 1000000000000I)

let selfTest () =
    let sample =
        parse "10 ORE => 10 A\n1 ORE => 1 B\n7 A, 1 B => 1 C\n7 A, 1 C => 1 D\n7 A, 1 D => 1 E\n7 A, 1 E => 1 FUEL"

    assert (ore sample 1I = 31I)
    assert (ore sample 2I = 62I)
    let r = parse "3 ORE => 2 A\n3 A => 1 FUEL"
    assert (ore r 2I = 9I)
    assert (maximumFuel r 9I = 2I)
    assert (maximumFuel r 0I = 0I)
