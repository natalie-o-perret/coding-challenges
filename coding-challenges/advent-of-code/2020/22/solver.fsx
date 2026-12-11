open System
open System.Collections.Generic

let rec game left right recursive =
    let left = Queue<int>(left: seq<int>)
    let right = Queue<int>(right: seq<int>)
    let seen = HashSet<string>()
    let mutable repeated = false

    while left.Count > 0 && right.Count > 0 && not repeated do
        let state = String.Join(",", left) + "/" + String.Join(",", right)

        if not (seen.Add state) then
            if not recursive then
                failwith "Non-terminating ordinary combat"

            repeated <- true
        else
            let a, b = left.Dequeue(), right.Dequeue()

            let winner =
                if recursive && a <= left.Count && b <= right.Count then
                    game (Seq.take a left) (Seq.take b right) true |> fst
                elif a > b then
                    1
                else
                    2

            if winner = 1 then
                left.Enqueue a
                left.Enqueue b
            else
                right.Enqueue b
                right.Enqueue a

    if repeated || right.Count = 0 then 1, left else 2, right

let solve (source: string) part =
    let blocks = source.Replace("\r\n", "\n").Trim().Split("\n\n")

    if blocks.Length <> 2 then
        failwith "Expected two players"

    let all = HashSet<int>()

    let decks =
        blocks
        |> Array.mapi (fun player block ->
            let lines = block.Split('\n')

            if lines.Length < 2 || lines[0] <> $"Player {player + 1}:" then
                failwith "Invalid player"

            lines[1..]
            |> Array.map (fun s ->
                if s = "" || not (Seq.forall Char.IsAsciiDigit s) then
                    failwith "Invalid card"

                let n = int s

                if n <= 0 || not (all.Add n) then
                    failwith "Invalid or duplicate card"

                n))

    let _, deck = game decks[0] decks[1] (part = 2)

    deck
    |> Seq.rev
    |> Seq.mapi (fun i card -> bigint (i + 1) * bigint card)
    |> Seq.sum
    |> string

let check () =
    let text = "Player 1:\n9\n2\n6\n3\n1\n\nPlayer 2:\n5\n8\n4\n7\n10"
    assert (solve text 1 = "306")
    assert (solve text 2 = "291")
    assert (game [ 43; 19 ] [ 2; 29; 14 ] true |> fst = 1)
