open System
open System.IO

let literalOverhead (literal: string) =
    if literal.Length < 2 || literal.[0] <> '"' || literal.[literal.Length - 1] <> '"' then
        invalidArg "literal" "Expected a quoted literal"

    let mutable overhead = 2
    let mutable index = 1

    let isHex c =
        "0123456789abcdefABCDEF".Contains(c: char)

    while index < literal.Length - 1 do
        let c = literal.[index]

        if c = '"' || int c < 32 then
            invalidArg "literal" "Unescaped quote or control character"

        if c <> '\\' then
            index <- index + 1
        elif
            index + 1 < literal.Length - 1
            && (literal.[index + 1] = '\\' || literal.[index + 1] = '"')
        then
            overhead <- overhead + 1
            index <- index + 2
        elif
            index + 3 < literal.Length - 1
            && literal.[index + 1] = 'x'
            && isHex literal.[index + 2]
            && isHex literal.[index + 3]
        then
            overhead <- overhead + 3
            index <- index + 4
        else
            invalidArg "literal" "Invalid escape"

    overhead

assert
    ([ "\"\""; "\"abc\""; "\"aaa\\\"aaa\""; "\"\\x27\"" ]
     |> List.sumBy literalOverhead = 12)

assert (literalOverhead "\"\\\\\"" = 3)
assert (literalOverhead "\"e\u0301🙂\"" = 2)

for invalid in
    [ ""
      "\""
      "abc"
      "\"\\q\""
      "\"\\x0\""
      "\"\\xgg\""
      "\"a\"b\""
      "\"\\\""
      "\"\t\"" ] do
    let rejected =
        try
            literalOverhead invalid |> ignore
            false
        with :? ArgumentException ->
            true

    assert rejected

File.ReadAllLines("../input.txt")
|> Array.sumBy literalOverhead
|> printfn "F#: %d"
