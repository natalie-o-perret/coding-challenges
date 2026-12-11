open System
open System.IO
open System.Collections.Generic

let solve (source: string) =
    let values =
        source.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)
        |> Array.map bigint.Parse

    if values.Length = 0 then
        failwith "empty frequency list"

    let mutable total = 0I

    let prefixes =
        values
        |> Array.mapi (fun i value ->
            let p = total in
            total <- total + value
            (p, i))

    if total = 0I then
        let seen = HashSet<bigint>()
        seen.Add 0I |> ignore
        let mutable frequency = 0I

        values
        |> Array.pick (fun value ->
            frequency <- frequency + value
            if seen.Add frequency then None else Some frequency)
        |> Some
    else
        let direction = if total > 0I then 1I else -1I
        let step = abs total
        // Only neighbouring prefix levels in a residue can give the earliest repeat.
        let rows =
            prefixes
            |> Array.map (fun (p, i) -> let v = p * direction in (((v % step) + step) % step, v, i))
            |> Array.sort

        let mutable previous: (bigint * bigint * int) option = None
        let mutable best = None

        for residue, value, index in rows do
            match previous with
            | Some(r, old, first) when r = residue ->
                let time =
                    if old = value then
                        bigint index
                    else
                        (value - old) / step * bigint values.Length + bigint first

                match best with
                | Some(t, _) when t <= time -> ()
                | _ -> best <- Some(time, value * direction)

                if old <> value then
                    previous <- Some(residue, value, index)
            | _ -> previous <- Some(residue, value, index)

        best |> Option.map snd

assert (solve "+1\n-2\n+3\n+1" = Some 2I)
assert (solve "+3\n+3\n+4\n-2\n-4" = Some 10I)
assert (solve "-3\n-3\n-4\n+2\n+4" = Some -10I)
assert (solve "+1\n-1" = Some 0I)
assert (solve "+1000000000\n-999999999" = Some 1000000000I)
assert (solve "-1000000000\n+999999999" = Some -1000000000I)
assert (solve "+1" = None)

match solve (File.ReadAllText "../input.txt") with
| Some answer -> printfn "F#: %O" answer
| None -> failwith "frequency never repeats"
