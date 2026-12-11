open System.IO
open System.Text.RegularExpressions
open System.Collections.Generic

let parse (text: string) =
    let sections = text.Trim().Replace("\r\n", "\n").Split("\n\n")

    if sections.Length <> 2 || not (Regex.IsMatch(sections[1], "\\A[A-Za-z0-9]+\\z")) then
        failwith "Expected rules, a blank line, and one molecule"

    let rules =
        sections[0].Split '\n'
        |> Array.map (fun line ->
            let m = Regex.Match(line, "\\A([A-Za-z0-9]+) => ([A-Za-z0-9]+)\\z")

            if not m.Success then
                failwith "Invalid replacement rule"

            m.Groups[1].Value, m.Groups[2].Value)

    rules, sections[1]

let solve text =
    let rules, target = parse text
    let results = HashSet<string>()

    for left, right in rules do
        for i in 0 .. target.Length - left.Length do
            if target.Substring(i, left.Length) = left then
                results.Add(target.Substring(0, i) + right + target.Substring(i + left.Length))
                |> ignore

    results.Count

let sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n"
assert (solve (sample + "HOH") = 4)
assert (solve (sample + "HOHOHO") = 7)
assert (solve "H => OO\n\nH2O" = 1)
assert (solve "e => He\nH => HO\n\nHOe" = 2)
assert (solve "H => O\n\nHeH" = 2)
assert (solve "AA => B\n\nAAA" = 2)
assert (solve "H => H\nH => H\n\nHH" = 1)

for invalid in [ "H => HO\nHOH"; "H => H!\n\nH"; "H => O\n\nH\nO"; " => O\n\nH" ] do
    assert
        (try
            parse invalid |> ignore
            false
         with _ ->
             true)

printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))
