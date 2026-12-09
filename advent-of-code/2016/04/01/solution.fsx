open System
open System.IO
open System.Text.RegularExpressions

let solve (s: string) part =

    let mutable total = 0L
    let mutable found = None

    for raw in s.Trim().Split('\n') do
        let m = Regex.Match(raw.TrimEnd('\r'), @"^([a-z-]+)-([0-9]+)\[([a-z]{5})\]$")

        if not m.Success then
            failwith "invalid room"

        let name, id = m.Groups[1].Value, int m.Groups[2].Value

        let checksum =
            name
            |> Seq.filter ((<>) '-')
            |> Seq.countBy (fun c -> c)
            |> Seq.sortBy (fun (c, n) -> -n, c)
            |> Seq.truncate 5
            |> Seq.map fst
            |> Seq.toArray
            |> String

        if checksum = m.Groups[3].Value then
            total <- total + int64 id

            let decoded =
                name
                |> Seq.map (fun c ->
                    if c = '-' then
                        ' '
                    else
                        char (int 'a' + (int c - int 'a' + id % 26) % 26))
                |> Seq.toArray
                |> String

            if decoded = "northpole object storage" then
                found <- Some(int64 id)

    string (
        if part = 1 then
            total
        else
            found |> Option.defaultWith (fun () -> failwith "northpole room missing")
    )

assert
    (solve
        "aaaaa-bbb-z-y-x-123[abxyz]\na-b-c-d-e-f-g-h-987[abcde]\nnot-a-real-room-404[oarel]\ntotally-real-room-200[decoy]\nmnqsgonkd-naidbs-rsnqzfd-1[ndsqa]"
        1 = [| "1515"; "1" |][1 - 1])

printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 1)
