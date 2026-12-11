open System

let solve (source: string) _part =
    let words = source.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)

    if
        words.Length <> 2
        || (words |> Array.exists (fun s -> not (Seq.forall Char.IsAsciiDigit s)))
    then
        failwith "Expected two public keys"

    let keys = words |> Array.map int64

    if keys |> Array.exists (fun n -> n <= 0L || n >= 20201227L) then
        failwith "Public key out of range"

    let mutable value = 1L
    let mutable encryption = 1L
    let mutable loop = 0

    while value <> keys[0] && loop < 20201227 do
        value <- value * 7L % 20201227L
        encryption <- encryption * keys[1] % 20201227L
        loop <- loop + 1

    if value <> keys[0] then
        failwith "Public key outside subject subgroup"

    string encryption

let check () =
    assert (solve "5764801\n17807724" 1 = "14897079")
    assert (solve "1\n7" 1 = "1")
    assert (solve "7\n49" 1 = "49")
