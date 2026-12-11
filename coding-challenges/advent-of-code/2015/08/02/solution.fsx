open System.IO

let encodingOverhead (literal: string) =
    2 + (literal |> Seq.filter (fun c -> c = '"' || c = '\\') |> Seq.length)

assert
    ([ "\"\""; "\"abc\""; "\"aaa\\\"aaa\""; "\"\\x27\"" ]
     |> List.sumBy encodingOverhead = 19)

assert (encodingOverhead "\"\\\\\"" = 6)
assert (encodingOverhead "\"e\u0301🙂\"" = 4)
assert (encodingOverhead "" = 2)

File.ReadAllLines("../input.txt")
|> Array.sumBy encodingOverhead
|> printfn "F#: %d"
