open System.IO
open System.Text

let validInput (text: string) =
    text.Length > 0 && Seq.forall (fun digit -> digit >= '0' && digit <= '9') text

let lookAndSay (text: string) =
    let output = StringBuilder()
    let mutable start = 0

    while start < text.Length do
        let mutable finish = start + 1

        while finish < text.Length && text[finish] = text[start] do
            finish <- finish + 1

        output.Append(finish - start).Append(text[start]) |> ignore
        start <- finish

    output.ToString()

for source, expected in
    [ "1", "11"
      "11", "21"
      "21", "1211"
      "1211", "111221"
      "111221", "312211"
      "", ""
      "111111111111", "121" ] do
    assert (lookAndSay source = expected)

assert (validInput "0123456789")
assert (not (validInput ""))
assert (not (validInput "12x"))
assert (not (validInput "\u0661"))

let mutable sequence = File.ReadAllText("../input.txt").Trim()

if not (validInput sequence) then
    invalidArg "input" "Input must be non-empty ASCII decimal digits"

for _ in 1..50 do
    sequence <- lookAndSay sequence

printfn "F#: %d" sequence.Length
