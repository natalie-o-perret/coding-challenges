open System
open System.IO

let rotate (s: string) n =
    let n = ((n % s.Length) + s.Length) % s.Length
    s.Substring(s.Length - n) + s.Substring(0, s.Length - n)

let rec apply (s: string) (line: string) inverse =
    let t = line.Split(' ', StringSplitOptions.RemoveEmptyEntries)

    let idx (text: string) =
        let i = int text

        if i < 0 || i >= s.Length then
            failwith "Index out of bounds"

        i

    match t with
    | [| "swap"; "position"; a; "with"; "position"; b |] ->
        let a, b = idx a, idx b
        let chars = s.ToCharArray()
        let tmp = chars[a]
        chars[a] <- chars[b]
        chars[b] <- tmp
        String chars
    | [| "swap"; "letter"; a; "with"; "letter"; b |] ->
        if a.Length <> 1 || b.Length <> 1 || not (s.Contains(a)) || not (s.Contains(b)) then
            failwith "Unknown letter"

        s
        |> Seq.map (fun c ->
            if c = a[0] then b[0]
            elif c = b[0] then a[0]
            else c)
        |> Seq.toArray
        |> String
    | [| "rotate"; direction; n; unit |] when
        (direction = "left" || direction = "right") && (unit = "step" || unit = "steps")
        ->
        let n = int n

        if n < 0 then
            failwith "Negative rotation"

        rotate
            s
            ((n % s.Length)
             * (if direction = "left" then -1 else 1)
             * (if inverse then -1 else 1))
    | [| "rotate"; "based"; "on"; "position"; "of"; "letter"; c |] ->
        if c.Length <> 1 || not (s.Contains c) then
            failwith "Unknown letter"

        if inverse then
            let candidates =
                [ for i in 0 .. s.Length - 1 do
                      let p = rotate s i in

                      if apply p line false = s then
                          yield p ]
                |> List.distinct

            match candidates with
            | [ p ] -> p
            | _ -> failwith "Ambiguous or impossible rotate inversion"
        else
            let i = s.IndexOf(c, StringComparison.Ordinal)
            rotate s (1 + i + (if i >= 4 then 1 else 0))
    | [| "reverse"; "positions"; a; "through"; b |] ->
        let a, b = idx a, idx b

        if a > b then
            failwith "Reversed bounds"

        let chars = s.ToCharArray()
        Array.Reverse(chars, a, b - a + 1)
        String chars
    | [| "move"; "position"; a; "to"; "position"; b |] ->
        let a, b = idx a, idx b
        let a, b = if inverse then b, a else a, b
        s.Remove(a, 1).Insert(b, string s[a])
    | _ -> failwith "Invalid instruction"

let solve (source: string) (password: string) inverse =
    if
        password.Length = 0
        || (password |> Seq.distinct |> Seq.length) <> password.Length
    then
        failwith "Password requires distinct letters"

    let lines = source.Split('\n') |> Array.map _.Trim() |> Array.filter ((<>) "")
    let lines = if inverse then Array.rev lines else lines
    Array.fold (fun s line -> apply s line inverse) password lines

assert (solve "swap position 0 with position 7\nmove position 1 to position 6" "abcdefgh" false = "hcdefgba")
let op = "rotate based on position of letter d"
assert (solve op (solve op "abcdefgh" false) true = "abcdefgh")

let ambiguous =
    try
        solve "rotate based on position of letter a" "abcde" true |> ignore
        false
    with _ ->
        true

assert ambiguous
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") "abcdefgh" false)
