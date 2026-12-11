open System
open System.IO
open System.Text.RegularExpressions

let solve (s: string) part =

    let board =
        if part = 1 then
            [| "123"; "456"; "789" |]
        else
            [| "  1  "; " 234 "; "56789"; " ABC "; "  D  " |]

    let mutable x, y = if part = 1 then 1, 1 else 0, 2
    let code = Text.StringBuilder()

    for line in s.Trim().Split('\n') do
        for c in line.TrimEnd('\r') do
            let dx, dy =
                match c with
                | 'U' -> 0, -1
                | 'D' -> 0, 1
                | 'L' -> -1, 0
                | 'R' -> 1, 0
                | _ -> failwith "invalid direction"

            let a, b = x + dx, y + dy

            if
                b >= 0
                && b < board.Length
                && a >= 0
                && a < board[b].Length
                && board[b][a] <> ' '
            then
                x <- a
                y <- b

        code.Append(board[y][x]) |> ignore

    code.ToString()

assert (solve "ULL\nRRDDD\nLURDL\nUUUUD" 2 = [| "1985"; "5DB3" |][2 - 1])
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)
