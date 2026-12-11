open System.IO
open System.Text.RegularExpressions
open System.Collections.Generic

let solve (source: string) =
    let ids = HashSet<bigint>()

    let claims =
        source.Split '\n'
        |> Array.filter (fun line -> line.Trim() <> "")
        |> Array.map (fun line ->
            let m =
                Regex.Match(line, @"^\s*#([0-9]+) @ ([0-9]+),([0-9]+): ([0-9]+)x([0-9]+)\s*$")

            if not m.Success then
                failwith "invalid claim"

            let v = [| for i in 1..5 -> bigint.Parse m.Groups[i].Value |]

            if v[3] = 0I || v[4] = 0I || not (ids.Add v[0]) then
                failwith "empty or duplicate claim"

            v[0], v[1], v[2], v[1] + v[3], v[2] + v[4])

    let overlapping = HashSet<bigint>()

    for i in 0 .. claims.Length - 1 do
        let id, x, y, r, b = claims[i]

        for j in 0 .. i - 1 do
            let other, ox, oy, oright, obottom = claims[j]

            if x < oright && ox < r && y < obottom && oy < b then
                overlapping.Add id |> ignore
                overlapping.Add other |> ignore

    match
        claims
        |> Array.choose (fun (id, _, _, _, _) -> if overlapping.Contains id then None else Some id)
    with
    | [| answer |] -> answer
    | _ -> failwith "expected exactly one intact claim"

assert (solve "#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2" = 3I)
assert (solve "#42 @ 999999999,0: 2x2" = 42I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))
