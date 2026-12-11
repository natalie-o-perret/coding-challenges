open System

let cups (source: string) total moves =
    let text = source.Trim()

    if not (Seq.forall (fun c -> c >= '1' && c <= '9') text) then
        failwith "Invalid cup labels"

    let labels = text |> Seq.map (fun c -> int c - int '0') |> Seq.toArray

    if
        labels.Length < 4
        || Array.sort labels <> [| 1 .. labels.Length |]
        || total < labels.Length
        || moves < 0
    then
        failwith "Labels must permute 1 through cup count"

    let links = Array.zeroCreate (total + 1)
    let mutable previous = labels[0]

    for label in labels[1..] do
        links[previous] <- label
        previous <- label

    for label in labels.Length + 1 .. total do
        links[previous] <- label
        previous <- label

    links[previous] <- labels[0]
    let mutable current = labels[0]

    for _ in 1..moves do
        let a = links[current]
        let b = links[a]
        let c = links[b]
        let mutable destination = if current = 1 then total else current - 1

        while destination = a || destination = b || destination = c do
            destination <- if destination = 1 then total else destination - 1

        links[current] <- links[c]
        links[c] <- links[destination]
        links[destination] <- a
        current <- links[current]

    links

let solve (source: string) part =
    if part = 2 then
        let links = cups source 1000000 10000000
        string (int64 links[1] * int64 links[links[1]])
    else
        let links = cups source (source.Trim().Length) 100
        let answer = Text.StringBuilder()
        let mutable label = links[1]

        while label <> 1 do
            answer.Append(label) |> ignore
            label <- links[label]

        string answer

let check () =
    let links = cups "389125467" 9 10
    assert (links[1] = 9 && links[9] = 2)
    assert (solve "389125467" 1 = "67384529")
    assert ((cups "1234" 4 1)[1] = 2)
