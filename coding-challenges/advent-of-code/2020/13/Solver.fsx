open System

let natural (s: string) =
    if s = "" || not (Seq.forall Char.IsAsciiDigit s) then
        invalidArg "source" "Invalid integer"

    bigint.Parse s

let modulo (n: bigint) (m: bigint) = (n % m + m) % m

let inverse a m =
    let rec euclid r s x y =
        if s = 0I then x else euclid s (r % s) y (x - r / s * y)

    modulo (euclid a m 1I 0I) m

let solve (source: string) part =
    let lines = source.Trim().Replace("\r\n", "\n").Split('\n')

    if lines.Length <> 2 then
        invalidArg "source" "Invalid schedule"

    let time = natural lines[0]

    let buses =
        lines[1].Split(',')
        |> Array.indexed
        |> Array.choose (fun (i, s) ->
            if s = "x" then
                None
            else
                let b = natural s in

                if b <= 0I then
                    invalidArg "source" "Invalid bus"
                else
                    Some(bigint i, b))

    if buses.Length = 0 then
        invalidArg "source" "No buses"

    if part = 1 then
        let wait, bus = buses |> Array.map (fun (_, b) -> modulo -time b, b) |> Array.min in wait * bus
    else
        let mutable t = 0I
        let mutable period = 1I

        for offset, bus in buses do
            let g = bigint.GreatestCommonDivisor(period, bus)
            let delta = -offset - t

            if delta % g <> 0I then
                invalidArg "source" "Inconsistent schedule"

            let m = bus / g

            let step =
                if m = 1I then
                    0I
                else
                    modulo (delta / g * inverse (period / g) m) m

            t <- t + period * step
            period <- period * m
            t <- modulo t period

        t

assert (solve "939\n7,13,x,x,59,x,31,19" 1 = 295I)
assert (solve "939\n7,13,x,x,59,x,31,19" 2 = 1068781I)
assert (solve "0\n6,x,8" 2 = 6I)
assert (solve "10\n5,7" 1 = 0I)
