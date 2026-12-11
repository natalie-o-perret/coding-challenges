#load "../../common/md5.fsx"

open System
open System.IO
open System.Text.RegularExpressions

let password door part zeros size =
    let output = Array.create size '\000'
    let mutable filled, index = 0, 0L

    while filled < size do
        let h = Md5.hex (door + string index)
        index <- index + 1L

        if h.StartsWith(String.replicate zeros "0", StringComparison.Ordinal) then
            if part = 1 then
                output[filled] <- h[zeros]
                filled <- filled + 1
            else
                let p = int h[zeros] - int '0'

                if p >= 0 && p < size && output[p] = '\000' then
                    output[p] <- h[zeros + 1]
                    filled <- filled + 1

    String output

let solve (s: string) part =

    let door = s.Trim()

    if door.Length = 0 || Seq.exists Char.IsWhiteSpace door then
        failwith "invalid door id"

    password door part 5 8

assert (password "abc" 1 1 2 = "89" && password "abc" 2 1 2 = "30")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 1)
