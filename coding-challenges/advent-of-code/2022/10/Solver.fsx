module Day10

let solve (input: string) part =
    let mutable cycle = 0
    let mutable x = 1
    let mutable strength = 0
    let pixels = ResizeArray<char>()

    let tick () =
        pixels.Add(if abs (cycle % 40 - x) <= 1 then '#' else '.')
        cycle <- cycle + 1

        if cycle <= 220 && (cycle - 20) % 40 = 0 then
            strength <- strength + cycle * x

    for line in
        input.Split(
            '\n',
            System.StringSplitOptions.RemoveEmptyEntries
            ||| System.StringSplitOptions.TrimEntries
        ) do
        tick ()

        if line.StartsWith "addx " then
            tick ()
            x <- x + int line[5..]
        elif line <> "noop" then
            failwith "Invalid instruction"

    if part = 1 then
        string strength
    else
        pixels |> Seq.chunkBySize 40 |> Seq.map System.String |> String.concat "\n"
