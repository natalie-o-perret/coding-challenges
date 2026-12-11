open System

let decode (text: string) width height part =
    let text = text.Trim()
    let size = width * height

    if
        text.Length = 0
        || text.Length % size <> 0
        || Seq.exists (fun c -> c < '0' || c > '9') text
    then
        failwith "invalid image"

    let layers = text.ToCharArray() |> Array.chunkBySize size

    if part = 1 then
        let count c layer =
            layer |> Array.filter ((=) c) |> Array.length

        let layer = layers |> Array.minBy (count '0')
        string (count '1' layer * count '2' layer)
    else
        Array.init size (fun i ->
            match layers |> Array.map (fun l -> l[i]) |> Array.tryFind ((<>) '2') with
            | Some '1' -> '#'
            | Some '0'
            | Some '2'
            | None -> ' '
            | _ -> failwith "invalid visible pixel")
        |> Array.chunkBySize width
        |> Array.map (fun row -> String(row))
        |> String.concat "\n"

let solve text part = decode text 25 6 part

let check () =
    decode "123456789012" 3 2 1 = "1" && decode "0222112222120000" 2 2 2 = " #\n# "
