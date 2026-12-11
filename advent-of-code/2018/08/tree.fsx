open System
open System.Numerics

type Frame =
    { mutable Children: int
      Metadata: int
      Values: Collections.Generic.List<bigint> }

let solve (source: string) =
    let data =
        source.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun t ->
            if Seq.exists (fun c -> c < '0' || c > '9') t then
                failwith "Invalid integer"

            BigInteger.Parse(t, Globalization.CultureInfo.InvariantCulture))

    let mutable index = 0

    let header () =
        if data.Length - index < 2 then
            failwith "Truncated header"

        if data.[index] > bigint Int32.MaxValue || data.[index + 1] > bigint Int32.MaxValue then
            failwith "Count overflow"

        let frame =
            { Children = int data.[index]
              Metadata = int data.[index + 1]
              Values = Collections.Generic.List<bigint>() }

        index <- index + 2
        frame

    let stack = Collections.Generic.Stack<Frame>()
    stack.Push(header ())
    let mutable total = 0I
    let mutable value = 0I

    while stack.Count > 0 do
        let frame = stack.Peek()

        if frame.Children > 0 then
            frame.Children <- frame.Children - 1
            stack.Push(header ())
        else
            if frame.Metadata > data.Length - index then
                failwith "Truncated metadata"

            value <- 0I

            for i in index .. index + frame.Metadata - 1 do
                let n = data.[i]
                total <- total + n

                if frame.Values.Count = 0 then
                    value <- value + n
                elif n > 0I && n <= bigint frame.Values.Count then
                    value <- value + frame.Values.[int n - 1]

            index <- index + frame.Metadata
            stack.Pop() |> ignore

            if stack.Count > 0 then
                stack.Peek().Values.Add(value)

    if index <> data.Length then
        failwith "Trailing data"

    total, value

let checks () =
    assert (solve "2 3 0 3 10 11 12 1 1 0 1 99 2 1 1 2" = (138I, 66I))
    assert (solve "1 3 0 1 7 0 1 2" = (10I, 7I))

    for source in [ ""; "0"; "0 1"; "0 0 1"; "-1 0"; "0 -1" ] do
        let rejected =
            try
                solve source |> ignore
                false
            with _ ->
                true

        assert rejected
