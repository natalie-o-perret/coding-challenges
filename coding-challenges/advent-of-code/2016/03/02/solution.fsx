open System
open System.IO
open System.Text.RegularExpressions

let solve (s: string) part =

    let rows =
        s.Trim().Split('\n')
        |> Array.map (fun l ->
            l.Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)
            |> Array.map int64)

    if rows |> Array.exists (fun r -> r.Length <> 3 || Array.exists ((>=) 0L) r) then
        failwith "invalid row"

    let triangles =
        if part = 1 then
            rows
        else
            if rows.Length % 3 <> 0 then
                failwith "incomplete group"

            [| for i in 0..3 .. rows.Length - 1 do
                   for j in 0..2 do
                       yield [| rows[i][j]; rows[i + 1][j]; rows[i + 2][j] |] |]

    triangles
    |> Array.filter (fun r -> let a = Array.sort r in a[0] > a[2] - a[1])
    |> Array.length
    |> string

assert (solve "101 301 501\n102 302 502\n103 303 503\n201 401 601\n202 402 602\n203 403 603" 2 = [| "3"; "6" |][2 - 1])
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)
