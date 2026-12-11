open System
open System.IO
open System.Collections.Generic

let checksum (source: string) =
    let rows = source.Split('\n') |> Array.map _.Trim() |> Array.filter ((<>) "")

    let field (line: string) (prefix: string) (suffix: string) =
        if not (line.StartsWith prefix && line.EndsWith suffix) then
            failwith "Invalid blueprint"

        line.Substring(prefix.Length, line.Length - prefix.Length - suffix.Length)

    if rows.Length < 2 || (rows.Length - 2) % 9 <> 0 then
        failwith "Invalid blueprint blocks"

    let mutable state = field rows[0] "Begin in state " "."

    let steps =
        Int64.Parse(field rows[1] "Perform a diagnostic checksum after " " steps.")

    if steps < 0L then
        failwith "Negative step count"

    let rules = Dictionary<string, (bool * int64 * string) array>()

    for offset in 2..9 .. rows.Length - 1 do
        let name = field rows[offset] "In state " ":"

        if name = "" || rules.ContainsKey name then
            failwith "Invalid or duplicate state"

        let branches =
            Array.init 2 (fun value ->
                let i = offset + 1 + 4 * value

                if rows[i] <> sprintf "If the current value is %d:" value then
                    failwith "Invalid branch"

                let write =
                    match field rows[i + 1] "- Write the value " "." with
                    | "0" -> false
                    | "1" -> true
                    | _ -> failwith "Invalid write"

                let direction =
                    match field rows[i + 2] "- Move one slot to the " "." with
                    | "left" -> -1L
                    | "right" -> 1L
                    | _ -> failwith "Invalid direction"

                write, direction, field rows[i + 3] "- Continue with state " ".")

        rules.Add(name, branches)

    if
        not (rules.ContainsKey state)
        || (rules.Values
            |> Seq.exists (Array.exists (fun (_, _, next) -> not (rules.ContainsKey next))))
    then
        failwith "Undefined state"

    let tape = HashSet<int64>()
    let mutable position = 0L

    for _ in 1L .. steps do
        let write, direction, next = rules[state][if tape.Contains position then 1 else 0]

        if write then
            tape.Add position |> ignore
        else
            tape.Remove position |> ignore

        position <- position + direction
        state <- next

    tape.Count

let test =
    "Begin in state A.\nPerform a diagnostic checksum after 2 steps.\nIn state A:\nIf the current value is 0:\n- Write the value 1.\n- Move one slot to the right.\n- Continue with state A.\nIf the current value is 1:\n- Write the value 0.\n- Move one slot to the left.\n- Continue with state A."

assert (checksum test = 2)
File.ReadAllText "../input.txt" |> checksum |> printfn "F#: %d"
