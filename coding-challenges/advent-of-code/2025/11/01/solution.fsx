open System
open System.IO
open System.Collections.Generic
open System.Text.RegularExpressions

let solve (source: string) required =
    let graph = Dictionary<string, string array>()

    for line in source.Split('\n') |> Array.filter (String.IsNullOrWhiteSpace >> not) do
        let fields = line.TrimEnd('\r').Split(':')

        if fields.Length <> 2 || not (Regex.IsMatch(fields.[0], "^[a-z]+$")) then
            failwith "invalid device"

        let neighbours = fields.[1].Split(' ', StringSplitOptions.RemoveEmptyEntries)

        if neighbours |> Array.exists (fun name -> not (Regex.IsMatch(name, "^[a-z]+$"))) then
            failwith "invalid output"

        graph.Add(fields.[0], neighbours)

    let memo = Dictionary<string * int, bigint>()
    let visiting = HashSet<string * int>()

    let rec paths node seen =
        let seen =
            seen
            ||| (if node = "dac" then 1
                 elif node = "fft" then 2
                 else 0)

        let state = node, seen

        if node = "out" then
            if not required || seen = 3 then 1I else 0I
        elif memo.ContainsKey state then
            memo.[state]
        else
            if not (visiting.Add state) then
                failwith "cyclic device graph"

            let total =
                match graph.TryGetValue node with
                | true, neighbours -> neighbours |> Array.sumBy (fun child -> paths child seen)
                | _ -> 0I

            visiting.Remove state |> ignore
            memo.[state] <- total
            total

    paths (if required then "svr" else "you") 0

assert (solve "you: a b\na: out\nb: out\n" false = 2I)
assert (solve "svr: dac\ndac: fft\nfft: out\n" true = 1I)
assert (solve "svr: fft\nfft: dac\ndac: out\n" true = 1I)
assert (solve "svr: fft\nfft: out\n" true = 0I)
printfn "F#: %A" (solve (File.ReadAllText "../input.txt") false)
