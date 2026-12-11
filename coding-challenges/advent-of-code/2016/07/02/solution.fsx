open System
open System.IO
open System.Text.RegularExpressions

let solve (s: string) part =

    s.Trim().Split('\n')
    |> Array.filter (fun raw ->
        let line = raw.TrimEnd('\r')

        if not (Regex.IsMatch(line, @"^[a-z]+(\[[a-z]+\][a-z]+)*$")) then
            failwith "invalid address"

        let chunks = Regex.Split(line, @"[\[\]]")

        let abba (c: string) =
            [ 0 .. c.Length - 4 ]
            |> List.exists (fun i -> c[i] = c[i + 3] && c[i + 1] = c[i + 2] && c[i] <> c[i + 1])

        let outside =
            chunks
            |> Array.mapi (fun i c -> i, c)
            |> Array.filter (fun (i, _) -> i % 2 = 0)
            |> Array.map snd

        let inside =
            chunks
            |> Array.mapi (fun i c -> i, c)
            |> Array.filter (fun (i, _) -> i % 2 = 1)
            |> Array.map snd

        if part = 1 then
            Array.exists abba outside && not (Array.exists abba inside)
        else
            outside
            |> Array.exists (fun c ->
                [ 0 .. c.Length - 3 ]
                |> List.exists (fun i ->
                    c[i] = c[i + 2]
                    && c[i] <> c[i + 1]
                    && Array.exists
                        (fun (inner: string) -> inner.Contains(String [| c[i + 1]; c[i]; c[i + 1] |]))
                        inside)))
    |> Array.length
    |> string

assert
    (solve
        "abba[mnop]qrst\nabcd[bddb]xyyx\naaaa[qwer]tyui\nioxxoj[asdfgh]zxcvbn\naba[bab]xyz\nxyx[xyx]xyx\naaa[kek]eke\nzazbz[bzb]cdb"
        2 = [| "2"; "3" |][2 - 1])

printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)
