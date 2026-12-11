open System
open System.Collections.Generic

let ancestors (tree: Dictionary<string, string>) start =
    let seen = HashSet<string>([ start ])
    let path = ResizeArray<string>()
    let mutable node = start

    while tree.ContainsKey node do
        node <- tree[node]

        if not (seen.Add node) then
            failwith "orbit cycle"

        path.Add node

    path |> Seq.toArray

let solve (text: string) part =
    let tree = Dictionary<string, string>()

    for line in text.Split((null: char array), StringSplitOptions.RemoveEmptyEntries) do
        let pair = line.Split(')')

        if
            pair.Length <> 2
            || Array.exists String.IsNullOrEmpty pair
            || not (tree.TryAdd(pair[1], pair[0]))
        then
            failwith "invalid orbit"

    if part = 1 then
        tree.Keys |> Seq.sumBy (fun n -> ancestors tree n |> Array.length |> int64)
    else
        if not (tree.ContainsKey "YOU" && tree.ContainsKey "SAN") then
            failwith "missing endpoints"

        let a, b = ancestors tree "YOU", ancestors tree "SAN"

        b
        |> Array.mapi (fun j n -> Array.tryFindIndex ((=) n) a |> Option.map (fun i -> int64 (i + j)))
        |> Array.choose id
        |> Array.min

let check () =
    let s = "COM)B B)C C)D D)E E)F B)G G)H D)I E)J J)K K)L"
    solve s 1 = 42L && solve (s + " K)YOU I)SAN") 2 = 4L
