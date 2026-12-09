open System

let solve (source: string) part =
    let lines = source.TrimEnd('\r', '\n').Split('\n')

    if lines |> Array.exists String.IsNullOrWhiteSpace then
        failwith "Expected expressions"

    lines
    |> Array.sumBy (fun line ->
        let mutable at = 0

        let space () =
            while at < line.Length && Char.IsWhiteSpace line[at] do
                at <- at + 1

        let rec expression minimum =
            space ()

            if at = line.Length then
                failwith "Missing operand"

            let mutable value =
                if line[at] = '(' then
                    at <- at + 1
                    let value = expression 0
                    space ()

                    if at = line.Length || line[at] <> ')' then
                        failwith "Missing parenthesis"

                    at <- at + 1
                    value
                else
                    let start = at

                    while at < line.Length && Char.IsAsciiDigit line[at] do
                        at <- at + 1

                    if at = start then
                        failwith "Expected number"

                    bigint.Parse(line.Substring(start, at - start))

            let mutable more = true

            while more do
                space ()

                if at = line.Length || (line[at] <> '+' && line[at] <> '*') then
                    more <- false
                else
                    let op = line[at]
                    let precedence = if part = 2 && op = '+' then 2 else 1

                    if precedence < minimum then
                        more <- false
                    else
                        at <- at + 1
                        let right = expression (precedence + 1)
                        value <- if op = '+' then value + right else value * right

            value

        let value = expression 0
        space ()

        if at <> line.Length then
            failwith "Trailing tokens"

        value)
    |> string

let check () =
    assert (solve "1 + 2 * 3 + 4 * 5 + 6" 1 = "71")
    assert (solve "1 + 2 * 3 + 4 * 5 + 6" 2 = "231")
    assert (solve "12 * (3 + 4)" 2 = "84")
