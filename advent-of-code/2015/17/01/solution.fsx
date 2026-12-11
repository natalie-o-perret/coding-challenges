open System
open System.IO

let solve target (source: string) =
    let capacities =
        source.Split('\n')
        |> Array.map _.Trim()
        |> Array.filter ((<>) "")
        |> Array.map int

    if target < 0 || Array.exists ((>) 0) capacities then
        failwith "Capacities and target must be nonnegative"

    let counts =
        capacities
        |> Array.fold
            (fun states capacity ->
                states
                |> Map.fold
                    (fun next (total, used) count ->
                        if total + capacity > target then
                            next
                        else
                            let key = total + capacity, used + 1
                            Map.add key (count + (Map.tryFind key next |> Option.defaultValue 0L)) next)
                    states)
            (Map.add (0, 0) 1L Map.empty)

    let ways =
        [ for used in 0 .. capacities.Length -> Map.tryFind (target, used) counts |> Option.defaultValue 0L ]

    List.sum ways, (List.tryFind ((<) 0L) ways |> Option.defaultValue 0L)

assert (solve 25 "20\n15\n10\n5\n5" = (4L, 3L))
assert (solve 150 "100\n50\n50\n75\n75\n150" = (4L, 1L))
assert (solve 5 "5\n5" = (2L, 2L))
assert (solve 6 "5" = (0L, 0L))
assert (solve 0 "" = (1L, 1L))
assert (solve 0 "0" = (2L, 1L))

File.ReadAllText "../input.txt" |> solve 150 |> fst |> printfn "F#: %d"
