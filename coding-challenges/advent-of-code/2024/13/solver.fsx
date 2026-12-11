open System
open System.Numerics
open System.Text.RegularExpressions

let rec gcd a b =
    if b = 0I then
        a, 1I, 0I
    else
        let g, x, y = gcd b (a % b)
        g, y, x - a / b * y

let floorDiv a b =
    let q = a / b
    if a % b < 0I then q - 1I else q

let cost (ax, ay, bx, by, px, py) limit =
    let valid a b =
        a >= 0I && b >= 0I && (limit |> Option.forall (fun m -> a <= m && b <= m))

    let det = ax * by - ay * bx

    if det <> 0I then
        let na, nb = px * by - py * bx, ax * py - ay * px

        if na % det = 0I && nb % det = 0I && valid (na / det) (nb / det) then
            3I * (na / det) + nb / det
        else
            0I
    elif ax * py <> ay * px || bx * py <> by * px then
        0I
    else
        let u, v, t = if ax <> 0I || bx <> 0I then ax, bx, px else ay, by, py

        if u = 0I && v = 0I then
            0I
        elif u = 0I then
            if t % v = 0I && valid 0I (t / v) then t / v else 0I
        elif v = 0I then
            if t % u = 0I && valid (t / u) 0I then 3I * (t / u) else 0I
        else
            let g, x, y = gcd u v

            if t % g <> 0I then
                0I
            else
                let a, b, da, db = x * (t / g), y * (t / g), v / g, u / g

                let lo, hi =
                    match limit with
                    | None -> -(floorDiv a da), floorDiv b db
                    | Some m ->
                        max (-(floorDiv a da)) (-(floorDiv (m - b) db)), min (floorDiv b db) (floorDiv (m - a) da)

                if lo > hi then
                    0I
                else
                    let k = if 3I * da >= db then lo else hi
                    3I * (a + k * da) + b - k * db

let solve (source: string) shifted =
    source.Replace("\r\n", "\n").Trim().Split("\n\n")
    |> Array.sumBy (fun block ->
        let m =
            Regex.Match(
                block,
                @"\AButton A: X\+(\d+), Y\+(\d+)\s+Button B: X\+(\d+), Y\+(\d+)\s+Prize: X=(\d+), Y=(\d+)\z"
            )

        if not m.Success then
            invalidArg "source" "Invalid claw machine"

        let v = [| for i in 1..6 -> BigInteger.Parse(m.Groups[i].Value) |]
        let offset = if shifted then 10000000000000I else 0I
        cost (v[0], v[1], v[2], v[3], v[4] + offset, v[5] + offset) (if shifted then None else Some 100I))

assert (cost (94I, 34I, 22I, 67I, 8400I, 5400I) (Some 100I) = 280I)
assert (cost (2I, 2I, 1I, 1I, 4I, 4I) None = 4I)
assert (cost (1I, 1I, 4I, 4I, 8I, 8I) None = 2I)
assert (cost (0I, 2I, 0I, 3I, 0I, 7I) None = 7I)
