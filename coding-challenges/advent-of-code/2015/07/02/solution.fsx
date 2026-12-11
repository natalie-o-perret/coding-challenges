open System
open System.IO
open System.Collections.Generic
open System.Text.RegularExpressions

let isWire (value: string) = Regex.IsMatch(value, "^[a-z]+$")

let checkOperand value =
    if not (isWire value) then
        if not (Regex.IsMatch(value, "^[0-9]+$") && (UInt16.TryParse value |> fst)) then
            failwithf "Invalid operand: %s" value

let parse (source: string) =
    let circuit = Dictionary<string, string array>()

    for line in source.Split('\n') |> Array.filter (String.IsNullOrWhiteSpace >> not) do
        let tokens =
            line.Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)

        if
            tokens.Length < 3
            || tokens.[tokens.Length - 2] <> "->"
            || not (isWire tokens.[tokens.Length - 1])
        then
            failwithf "Invalid instruction: %s" line

        let wire = tokens.[tokens.Length - 1]
        let expression = tokens.[.. tokens.Length - 3]

        match expression with
        | [| value |] -> checkOperand value
        | [| "NOT"; value |] -> checkOperand value
        | [| left; op; right |] when List.contains op [ "AND"; "OR"; "LSHIFT"; "RSHIFT" ] ->
            checkOperand left
            checkOperand right
        | _ -> failwithf "Invalid expression: %s" line

        if not (circuit.TryAdd(wire, expression)) then
            failwithf "Duplicate wire: %s" wire

    circuit

let evaluate (circuit: Dictionary<string, string array>) =
    let cache = Dictionary<string, int>()
    let visiting = HashSet<string>()

    let rec resolve (wire: string) =
        match UInt16.TryParse wire with
        | true, value -> int value
        | _ ->
            match cache.TryGetValue wire with
            | true, value -> value
            | _ ->
                if not (circuit.ContainsKey wire) then
                    failwithf "Missing wire: %s" wire

                if not (visiting.Add wire) then
                    failwithf "Circuit cycle at %s" wire

                let value =
                    match circuit.[wire] with
                    | [| value |] -> resolve value
                    | [| "NOT"; value |] -> ~~~(resolve value)
                    | [| left; op; right |] ->
                        let l, r = resolve left, resolve right

                        match op with
                        | "AND" -> l &&& r
                        | "OR" -> l ||| r
                        | "LSHIFT" -> if r >= 16 then 0 else l <<< r
                        | "RSHIFT" -> if r >= 16 then 0 else l >>> r
                        | _ -> failwith "Invalid operation"
                    | _ -> failwith "Invalid expression"

                visiting.Remove wire |> ignore
                cache.[wire] <- value &&& 65535
                cache.[wire]

    for wire in circuit.Keys do
        resolve wire |> ignore

    cache

let solve source =
    let circuit = parse source
    let first = (evaluate circuit).["a"]
    circuit.["b"] <- [| string first |]
    (evaluate circuit).["a"]

let sample =
    evaluate (
        parse "123 -> x\n456 -> y\nx AND y -> d\nx OR y -> e\nx LSHIFT 2 -> f\ny RSHIFT 2 -> g\nNOT x -> h\nNOT y -> i"
    )

assert ([ for wire in [ "d"; "e"; "f"; "g"; "h"; "i" ] -> sample.[wire] ] = [ 72; 507; 492; 114; 65412; 65079 ])
assert (solve "b LSHIFT 1 -> a\n1 -> b" = 4)
assert (solve "65535 LSHIFT 1 -> a" = 65534)
assert (solve "1 LSHIFT 16 -> a" = 0)
assert (solve "NOT 65535 -> a" = 0)

File.ReadAllText "../input.txt" |> solve |> printfn "F#: %d"
