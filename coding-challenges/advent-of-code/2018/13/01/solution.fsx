open System
open System.IO
open System.Collections.Generic

type Cart =
    { mutable X: int
      mutable Y: int
      mutable Direction: int
      mutable Turn: int
      mutable Alive: bool }

let solve (source: string) last =
    let tracks = Dictionary<int * int, char>()
    let carts = ResizeArray<Cart>()

    for y, line in source.Replace("\r", "").TrimEnd('\n').Split('\n') |> Array.indexed do
        for x, ch in line |> Seq.indexed do
            let d = "^>v<".IndexOf(ch)

            let track =
                if d >= 0 then
                    carts.Add(
                        { X = x
                          Y = y
                          Direction = d
                          Turn = 0
                          Alive = true }
                    )

                    if d % 2 = 0 then '|' else '-'
                else
                    ch

            if not (" -|/\\+".Contains(track)) then
                invalidArg "source" "Invalid track"

            if track <> ' ' then
                tracks[(x, y)] <- track

    if carts.Count = 0 then
        invalidArg "source" "No carts"

    let seen = HashSet<(int * int * int * int) list>()
    let mutable answer = None

    while answer.IsNone do
        let live =
            carts
            |> Seq.filter (fun c -> c.Alive)
            |> Seq.sortBy (fun c -> c.Y, c.X)
            |> Seq.toList

        if last && live.Length = 1 then
            answer <- Some(sprintf "%d,%d" live[0].X live[0].Y)
        elif live.IsEmpty then
            failwith "No surviving cart"
        else
            let state = live |> List.map (fun c -> c.X, c.Y, c.Direction, c.Turn)

            if not (seen.Add(state)) then
                failwith "No terminating collision"

            let occupied = Dictionary<int * int, Cart>()

            for c in live do
                occupied[(c.X, c.Y)] <- c

            for c in live do
                if c.Alive && answer.IsNone then
                    occupied.Remove((c.X, c.Y)) |> ignore
                    let dx, dy = [| (0, -1); (1, 0); (0, 1); (-1, 0) |][c.Direction]
                    c.X <- c.X + dx
                    c.Y <- c.Y + dy
                    let position = c.X, c.Y

                    if not (tracks.ContainsKey(position)) then
                        invalidArg "source" "Cart left track"

                    match occupied.TryGetValue(position) with
                    | true, other ->
                        c.Alive <- false
                        other.Alive <- false
                        occupied.Remove(position) |> ignore

                        if not last then
                            answer <- Some(sprintf "%d,%d" c.X c.Y)
                    | _ ->
                        match tracks[position] with
                        | '/' -> c.Direction <- c.Direction ^^^ 1
                        | '\\' -> c.Direction <- 3 - c.Direction
                        | '+' ->
                            c.Direction <- (c.Direction + c.Turn + 3) % 4
                            c.Turn <- (c.Turn + 1) % 3
                        | _ -> ()

                        occupied[position] <- c

    answer.Value

let sample = "/>-<\\\n|   |\n| /<+-\\\n| | | v\n\\>+</ |\n  |   ^\n  \\<->/"
assert (solve sample false = "2,0")
assert (solve sample true = "6,4")
assert (solve "><" false = "1,0")
assert (solve ">><" true = "1,0")

File.ReadAllText("../input.txt")
|> fun source -> solve source false |> printfn "F#: %s"
