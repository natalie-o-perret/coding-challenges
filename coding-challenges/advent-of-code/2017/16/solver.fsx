module Solver

let dance (source: string) size rounds =
    let positions = Array.init size id
    let labels = Array.init size id

    for move in source.Trim().Split(',') do
        let args = move.Substring 1

        match move[0] with
        | 's' ->
            let amount = int args

            if amount < 0 then
                failwith "negative spin"

            let shift = amount % size
            let copy = Array.copy positions

            for i in 0 .. size - 1 do
                positions[(i + shift) % size] <- copy[i]
        | 'x' ->
            let pair = args.Split('/') |> Array.map int

            if pair.Length <> 2 || Array.exists (fun n -> n < 0 || n >= size) pair then
                failwith "invalid exchange"

            let a, b = pair[0], pair[1]
            let temp = positions[a]
            positions[a] <- positions[b]
            positions[b] <- temp
        | 'p' ->
            let pair = args.Split('/')

            if pair.Length <> 2 || (pair |> Array.exists (fun s -> s.Length <> 1)) then
                failwith "invalid partner"

            let a, b = int (pair[0][0]) - int 'a', int (pair[1][0]) - int 'a'

            if a < 0 || b < 0 || a >= size || b >= size then
                failwith "invalid partner"

            for i in 0 .. size - 1 do
                if labels[i] = a then
                    labels[i] <- b
                elif labels[i] = b then
                    labels[i] <- a
        | _ -> failwith "invalid dance move"

    let power (permutation: int array) index =
        let mutable length, node = 1, permutation[index]

        while node <> index do
            length <- length + 1
            node <- permutation[node]

        node <- index

        for _ in 1 .. rounds % length do
            node <- permutation[node]

        node

    System.String(Array.init size (fun i -> char (int 'a' + power labels (power positions i))))

let solve source part =
    dance source 16 (if part = 1 then 1 else 1000000000)
