module Solver

let solve (source: string) part =
    let mutable depth, score, garbage = 0L, 0L, 0L
    let mutable inside, cancel = false, false

    for c in source.Trim() do
        if cancel then
            cancel <- false
        elif inside then
            match c with
            | '!' -> cancel <- true
            | '>' -> inside <- false
            | _ -> garbage <- garbage + 1L
        else
            match c with
            | '<' -> inside <- true
            | '{' ->
                depth <- depth + 1L
                score <- score + depth
            | '}' ->
                depth <- depth - 1L

                if depth < 0L then
                    failwith "unbalanced group"
            | ',' -> ()
            | _ -> failwith "invalid stream"

    if depth <> 0L || inside || cancel then
        failwith "incomplete stream"

    if part = 1 then score else garbage
