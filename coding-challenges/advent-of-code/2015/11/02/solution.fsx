open System.IO

let hasTwoPairs (password: string) =
    let pairs = System.Collections.Generic.HashSet<char>()
    let mutable i = 0

    while i + 1 < password.Length do
        if password.[i] = password.[i + 1] then
            pairs.Add(password.[i]) |> ignore
            i <- i + 2
        else
            i <- i + 1

    pairs.Count >= 2

let valid (password: string) =
    not (password |> Seq.exists (fun c -> "iol".Contains(c)))
    && (password
        |> Seq.windowed 3
        |> Seq.exists (fun a -> int a.[0] + 1 = int a.[1] && int a.[1] + 1 = int a.[2]))
    && hasTwoPairs password

let increment (password: string) =
    let letters = password.ToCharArray()
    let mutable i = letters.Length - 1

    while i >= 0 && letters.[i] = 'z' do
        letters.[i] <- 'a'
        i <- i - 1

    if i < 0 then
        failwith "No next eight-letter password"

    letters.[i] <- char (int letters.[i] + 1)

    match letters |> Array.tryFindIndex (fun c -> "iol".Contains(c)) with
    | Some j ->
        letters.[j] <- char (int letters.[j] + 1)

        for k in j + 1 .. letters.Length - 1 do
            letters.[k] <- 'a'
    | None -> ()

    System.String(letters)

let nextPassword (password: string) =
    if
        password.Length <> 8
        || not (password |> Seq.forall (fun c -> c >= 'a' && c <= 'z'))
    then
        failwith "Expected eight lowercase ASCII letters"

    let mutable candidate = increment password

    while not (valid candidate) do
        candidate <- increment candidate

    candidate

assert (not (hasTwoPairs "aaaa"))
assert (not (valid "abcaaaaa"))
assert (not (valid "hijklmmn"))
assert (nextPassword "abcdefgh" = "abcdffaa")
assert (nextPassword "abcdffaa" = "abcdffbb")
assert (nextPassword "ghijklmn" = "ghjaabcc")

File.ReadAllText("../input.txt").Trim()
|> nextPassword
|> nextPassword
|> printfn "F#: %s"
