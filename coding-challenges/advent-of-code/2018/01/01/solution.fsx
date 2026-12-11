open System
open System.IO

let solve (source: string) =
    let values =
        source.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)
        |> Array.map bigint.Parse

    if values.Length = 0 then
        failwith "empty frequency list"

    Array.sum values

assert (solve "+1\n-2\n+3\n+1" = 3I)
assert (solve "-4\n+4" = 0I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))
