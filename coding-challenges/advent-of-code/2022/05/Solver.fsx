module Day05

let solve (input: string) part =
    let halves =
        input.Replace("\r", "").Split("\n\n", 2, System.StringSplitOptions.None)

    let drawing = halves[0].Split('\n')

    let count =
        drawing[drawing.Length - 1].Split(' ', System.StringSplitOptions.RemoveEmptyEntries).Length

    let stacks = Array.init count (fun _ -> ResizeArray<char>())

    for row in drawing[.. drawing.Length - 2] |> Array.rev do
        for i in 0 .. count - 1 do
            if i * 4 + 1 < row.Length && row[i * 4 + 1] <> ' ' then
                stacks[i].Add row[i * 4 + 1]

    for line in halves[1].Split('\n', System.StringSplitOptions.RemoveEmptyEntries) do
        let words = line.Split(' ')
        let n, a, b = int words[1], int words[3] - 1, int words[5] - 1
        let moved = stacks[a].GetRange(stacks[a].Count - n, n) |> Seq.toArray
        stacks[a].RemoveRange(stacks[a].Count - n, n)
        stacks[b].AddRange(if part = 1 then Array.rev moved else moved)

    stacks |> Array.map (fun s -> s[s.Count - 1]) |> System.String
