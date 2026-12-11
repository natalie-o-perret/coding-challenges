module Day07

open System.Collections.Generic

let solve (input: string) part =
    let path = ResizeArray<string>()
    let sizes = Dictionary<string, int64>()
    let files = HashSet<string>()
    sizes["/"] <- 0L

    for line in
        input.Split(
            '\n',
            System.StringSplitOptions.RemoveEmptyEntries
            ||| System.StringSplitOptions.TrimEntries
        ) do
        if line = "$ cd /" then
            path.Clear()
        elif line = "$ cd .." then
            path.RemoveAt(path.Count - 1)
        elif line.StartsWith "$ cd " then
            path.Add line[5..]
            sizes.TryAdd("/" + System.String.Join("/", path), 0L) |> ignore
        elif line.StartsWith "dir " then
            sizes.TryAdd("/" + System.String.Join("/", Seq.append path [ line[4..] ]), 0L)
            |> ignore
        elif System.Char.IsDigit line[0] then
            let fields = line.Split(' ', 2)

            if files.Add(System.String.Join("/", path) + "/" + fields[1]) then
                for i in 0 .. path.Count do
                    let key = "/" + System.String.Join("/", path |> Seq.take i)

                    let old =
                        match sizes.TryGetValue key with
                        | true, v -> v
                        | _ -> 0L

                    sizes[key] <- old + int64 fields[0]
        elif line <> "$ ls" then
            failwith "Invalid listing"

    if part = 1 then
        sizes.Values |> Seq.filter (fun n -> n <= 100000L) |> Seq.sum
    else
        sizes.Values |> Seq.filter (fun n -> n >= sizes["/"] - 40000000L) |> Seq.min
