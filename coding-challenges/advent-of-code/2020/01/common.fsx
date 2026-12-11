open System

let solve (text: string) part =
    let ns =
        text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')
        |> Array.map (fun s ->
            if s = "" || not (Seq.forall (fun c -> c >= '0' && c <= '9') s) then
                failwith "invalid expense"

            bigint.Parse s)

    let rec choose start count remaining product =
        if count = 0 then
            if remaining = 0I then Some product else None
        else
            [ start .. ns.Length - 1 ]
            |> List.tryPick (fun i -> choose (i + 1) (count - 1) (remaining - ns[i]) (product * ns[i]))

    choose 0 (part + 1) 2020I 1I
    |> Option.defaultWith (fun () -> failwith "no expense combination")
