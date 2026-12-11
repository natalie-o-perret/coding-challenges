open System
open System.IO
open System.Collections.Generic
open Checked

let require condition =
    if not condition then
        failwith "invalid input or failed assertion"

let words (s: string) =
    s.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)

let solve (source: string) part =
    let banks = words source |> Array.map int64
    require (banks.Length > 0 && Array.forall (fun n -> n >= 0L) banks)
    let seen = Dictionary<string, int64>()
    let key () = System.String.Join(",", banks)
    let mutable steps = 0L

    while not (seen.ContainsKey(key ())) do
        seen[key ()] <- steps
        let index = Array.findIndex ((=) (Array.max banks)) banks
        let blocks = banks[index]
        banks[index] <- 0L

        for i in 0 .. banks.Length - 1 do
            banks[i] <- banks[i] + blocks / int64 banks.Length

        for k in 1 .. int (blocks % int64 banks.Length) do
            let i = (index + k) % banks.Length
            banks[i] <- banks[i] + 1L

        steps <- steps + 1L

    string (if part = 1 then steps else steps - seen[key ()])

assert (solve "0" 2 = "1")
assert (solve "1 1" 2 = "2")
assert (solve "0 2 7 0" 2 = "4")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)
