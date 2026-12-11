module Day

open System
open System.Numerics

let modulo (x: bigint) n = (x % n + n) % n

let inverse a n =
    let mutable r, t = n, 0I
    let mutable s, u = modulo a n, 1I

    while s <> 0I do
        let q = r / s
        let nr, nt = r - q * s, t - q * u
        r <- s
        s <- nr
        t <- u
        u <- nt

    if r <> 1I then
        failwith "Shuffle is not invertible"

    modulo t n

let affine (text: string) n =
    if n <= 1I then
        failwith "Invalid deck size"

    let mutable a, b = 1I, 0I

    for raw in text.Replace("\r", "").Split('\n') do
        if not (String.IsNullOrWhiteSpace raw) then
            let c, d =
                if raw = "deal into new stack" then
                    -1I, -1I
                elif raw.StartsWith "cut " then
                    1I, -BigInteger.Parse(raw.Substring 4)
                elif raw.StartsWith "deal with increment " then
                    let c = BigInteger.Parse(raw.Substring 20)

                    if BigInteger.GreatestCommonDivisor(c, n) <> 1I then
                        failwith "Increment must permute deck"

                    c, 0I
                else
                    failwith "Unknown shuffle"

            a <- modulo (c * a) n
            b <- modulo (c * b + d) n

    a, b

let repeat (aa, bb) count n =
    if count < 0I then
        failwith "Negative repetitions"

    let mutable a, b, e = aa, bb, count
    let mutable c, d = 1I, 0I

    while e > 0I do
        if e % 2I = 1I then
            c <- modulo (a * c) n
            d <- modulo (a * d + b) n

        let next = modulo (a * b + b) n
        a <- modulo (a * a) n
        b <- next
        e <- e / 2I

    c, d

let shuffle text n count pos backwards =
    let a, b = repeat (affine text n) count n
    modulo (if backwards then (pos - b) * inverse a n else a * pos + b) n

let answer text part2 =
    if part2 then
        shuffle text 119315717514047I 101741582076661I 2020I true
    else
        shuffle text 10007I 1I 2019I false

let checks () =
    let sample = "deal with increment 7\ndeal into new stack\ndeal into new stack"
    assert ([ for i in 0..9 -> shuffle sample 10I 1I (bigint i) true ] = [ 0I; 3I; 6I; 9I; 2I; 5I; 8I; 1I; 4I; 7I ])
    assert (shuffle "cut -3" 10I 7I 4I false = 5I)
    assert (shuffle "cut -3" 10I 7I 5I true = 4I)
    let n = BigInteger.Pow(10I, 80) + 7I

    assert
        (shuffle "cut 123456789012345678901234567890" n 11I 42I true = modulo
            (42I + 11I * 123456789012345678901234567890I)
            n)
