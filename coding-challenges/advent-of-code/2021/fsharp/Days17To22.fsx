#load "Common.fsx"

open System
open System.Numerics
open System.Collections.Generic
open System.Text.RegularExpressions
open Microsoft.FSharp.Core.Operators.Checked
open Common

let day17 (input: string) part =
    let m =
        Regex.Match(input.Trim(), @"^target area: x=(-?\d+)\.\.(-?\d+), y=(-?\d+)\.\.(-?\d+)$")

    require m.Success "Invalid target"

    let b =
        m.Groups
        |> Seq.skip 1
        |> Seq.map (fun g -> int64 (Int32.Parse g.Value))
        |> Seq.toArray

    let xlo, xhi, ylo, yhi = b[0], b[1], b[2], b[3]
    require (xlo <= xhi && ylo <= yhi) "Reversed target bounds"
    let times = Dictionary<int64, HashSet<int64>>()
    let tails = ResizeArray<int64 * int64>()
    let mutable last = 0L

    for initial in min xlo 0L .. max xhi 0L do
        let mutable x = 0L
        let mutable vx = initial
        let mutable time = 0L
        let mutable running = true

        while running do
            time <- time + 1L
            x <- x + vx
            vx <- vx - int64 (sign vx)

            if x >= xlo && x <= xhi then
                if not (times.ContainsKey time) then
                    times[time] <- HashSet()

                times[time].Add initial |> ignore
                last <- max last time

                if vx = 0L then
                    tails.Add(time, initial)

            running <- vx <> 0L && not (vx > 0L && x > xhi) && not (vx < 0L && x < xlo)

    require (not (tails.Count > 0 && ylo <= 0L && yhi >= 0L)) "Infinitely many hitting velocities and unbounded height"

    let maxTime =
        if tails.Count = 0 then
            last
        else
            2L * max (abs ylo) (abs yhi)

    let hits = HashSet<int64 * int64>()
    let persistent = HashSet<int64>()
    let sortedTails = tails |> Seq.sortBy fst |> Seq.toArray
    let mutable tailIndex = 0
    let mutable best = 0I

    let floor (a: bigint) (b: bigint) =
        let q, r = BigInteger.DivRem(a, b) in if r < 0I then q - 1I else q

    for t in 1L .. maxTime do
        while tailIndex < sortedTails.Length && fst sortedTails[tailIndex] <= t do
            persistent.Add(snd sortedTails[tailIndex]) |> ignore
            tailIndex <- tailIndex + 1

        let velocities = HashSet<int64>(persistent)

        match times.TryGetValue t with
        | true, transient -> velocities.UnionWith transient
        | _ -> ()

        if velocities.Count > 0 then
            let fall = bigint t * bigint (t - 1L) / 2I

            let low, high =
                int64 (-floor (-(bigint ylo + fall)) (bigint t)), int64 (floor (bigint yhi + fall) (bigint t))

            for vx in velocities do
                for vy in low..high do
                    if hits.Add(vx, vy) && vy > 0L then
                        best <- max best (bigint vy * bigint (vy + 1L) / 2I)

    require (hits.Count > 0) "No hitting velocity"
    if part = 1 then string best else string hits.Count

[<Struct>]
type Snail = { Value: bigint; Depth: int }

let parseSnail (text: string) =
    let mutable pos = 0
    let result = ResizeArray<Snail>()

    let rec parse depth =
        require (pos < text.Length) "Truncated snailfish number"

        if text[pos] = '[' then
            pos <- pos + 1
            parse (depth + 1)
            require (pos < text.Length && text[pos] = ',') "Expected comma"
            pos <- pos + 1
            parse (depth + 1)
            require (pos < text.Length && text[pos] = ']') "Expected closing bracket"
            pos <- pos + 1
        else
            let start = pos

            while pos < text.Length && Char.IsAsciiDigit text[pos] do
                pos <- pos + 1

            require (pos > start) "Expected a nonnegative regular number"

            result.Add
                { Value = BigInteger.Parse text[start .. pos - 1]
                  Depth = depth }

    require (text.StartsWith '[') "Expected a snailfish pair"
    parse 0
    require (pos = text.Length) "Trailing snailfish data"
    result.ToArray()

let addSnail (a: Snail array) (b: Snail array) =
    let values =
        ResizeArray(Array.append a b |> Array.map (fun s -> { s with Depth = s.Depth + 1 }))

    let mutable reducing = true

    while reducing do
        let mutable changed = false
        let mutable i = 0

        while not changed && i + 1 < values.Count do
            let left, right = values[i], values[i + 1]

            if left.Depth > 4 && left.Depth = right.Depth then
                if i > 0 then
                    values[i - 1] <-
                        { values[i - 1] with
                            Value = values[i - 1].Value + left.Value }

                if i + 2 < values.Count then
                    values[i + 2] <-
                        { values[i + 2] with
                            Value = values[i + 2].Value + right.Value }

                values[i] <- { Value = 0I; Depth = left.Depth - 1 }
                values.RemoveAt(i + 1)
                changed <- true

            i <- i + 1

        if not changed then
            i <- 0

            while not changed && i < values.Count do
                let s = values[i]

                if s.Value >= 10I then
                    values[i] <-
                        { Value = s.Value / 2I
                          Depth = s.Depth + 1 }

                    values.Insert(
                        i + 1,
                        { Value = (s.Value + 1I) / 2I
                          Depth = s.Depth + 1 }
                    )

                    changed <- true

                i <- i + 1

        reducing <- changed

    values.ToArray()

let magnitude (snail: Snail array) =
    let stack = ResizeArray<Snail>()

    for s in snail do
        stack.Add s

        while stack.Count > 1 && stack[stack.Count - 1].Depth = stack[stack.Count - 2].Depth do
            let left, right = stack[stack.Count - 2], stack[stack.Count - 1]
            stack.RemoveRange(stack.Count - 2, 2)

            stack.Add
                { Value = left.Value * 3I + right.Value * 2I
                  Depth = left.Depth - 1 }

    require (stack.Count = 1 && stack[0].Depth = 0) "Invalid snailfish structure"
    stack[0].Value

let day18 input part =
    let ns = lines input |> Array.map parseSnail
    require (ns.Length >= (if part = 1 then 1 else 2)) "Not enough snailfish numbers"

    if part = 1 then
        ns[1..] |> Array.fold addSnail ns[0] |> magnitude |> string
    else
        seq {
            for i = 0 to ns.Length - 1 do
                for j = 0 to ns.Length - 1 do
                    if i <> j then
                        magnitude (addSnail ns[i] ns[j])
        }
        |> Seq.max
        |> string

[<Struct>]
type Point3 = { X: int64; Y: int64; Z: int64 }

let plus a b =
    { X = a.X + b.X
      Y = a.Y + b.Y
      Z = a.Z + b.Z }

let minus a b =
    { X = a.X - b.X
      Y = a.Y - b.Y
      Z = a.Z - b.Z }

let orientations (points: Point3 array) =
    let permutations =
        [| [| 0; 1; 2 |]
           [| 0; 2; 1 |]
           [| 1; 0; 2 |]
           [| 1; 2; 0 |]
           [| 2; 0; 1 |]
           [| 2; 1; 0 |] |]

    [| for p in permutations do
           let inversions =
               seq {
                   for i = 0 to 2 do
                       for j = i + 1 to 2 do
                           if p[i] > p[j] then
                               1
               }
               |> Seq.sum

           for sx in [ -1L; 1L ] do
               for sy in [ -1L; 1L ] do
                   for sz in [ -1L; 1L ] do
                       if sx * sy * sz = (if inversions % 2 = 0 then 1L else -1L) then
                           yield
                               points
                               |> Array.map (fun point ->
                                   let v = [| point.X; point.Y; point.Z |] in

                                   { X = v[p[0]] * sx
                                     Y = v[p[1]] * sy
                                     Z = v[p[2]] * sz }) |]

let day19 input part =
    let scanners =
        blocks input
        |> Array.map (fun block ->
            let rows = lines block
            require (rows.Length > 1 && Regex.IsMatch(rows[0], @"^--- scanner \d+ ---$")) "Invalid scanner header"

            let points =
                rows[1..]
                |> Array.map (fun l ->
                    require (Regex.IsMatch(l, @"^-?\d+,-?\d+,-?\d+$")) "Invalid beacon"
                    let n = numbers l
                    { X = n[0]; Y = n[1]; Z = n[2] })

            require ((Array.distinct points).Length = points.Length) "Repeated beacon"
            points)

    require (scanners.Length > 0) "Missing scanners"
    let beacons = HashSet<Point3>(scanners[0])
    let positions = ResizeArray<Point3>()
    positions.Add { X = 0L; Y = 0L; Z = 0L }
    let unresolved = ResizeArray(scanners[1..] |> Array.map orientations)

    while unresolved.Count > 0 do
        let mutable progress = false

        for i = unresolved.Count - 1 downto 0 do
            let mutable found = false

            for rotated in unresolved[i] do
                if not found then
                    let votes = Dictionary<Point3, int>()

                    for a in beacons do
                        for b in rotated do
                            let shift = minus a b

                            let previous =
                                match votes.TryGetValue shift with
                                | true, n -> n
                                | _ -> 0

                            votes[shift] <- previous + 1

                    for KeyValue(shift, count) in votes do
                        if
                            not found
                            && count >= 12
                            && (rotated
                                |> Array.filter (fun b -> beacons.Contains(plus b shift))
                                |> Array.length)
                               >= 12
                        then
                            beacons.UnionWith(rotated |> Array.map (fun b -> plus b shift))
                            positions.Add shift
                            unresolved.RemoveAt i
                            found <- true
                            progress <- true

        require progress "Scanners cannot be aligned with twelve overlapping beacons"

    if part = 1 then
        string beacons.Count
    else
        seq {
            for a in positions do
                for b in positions do
                    abs (bigint a.X - bigint b.X)
                    + abs (bigint a.Y - bigint b.Y)
                    + abs (bigint a.Z - bigint b.Z)
        }
        |> Seq.max
        |> string

let enhance input steps =
    let chunks = blocks input
    require (chunks.Length = 2) "Expected algorithm and image"
    let algorithm, image = chunks[0], lines chunks[1]

    require
        (algorithm.Length = 512 && algorithm |> Seq.forall (fun c -> c = '#' || c = '.'))
        "Invalid enhancement algorithm"

    require
        (image.Length > 0
         && image[0].Length > 0
         && image
            |> Array.forall (fun r -> r.Length = image[0].Length && r |> Seq.forall (fun c -> c = '#' || c = '.')))
        "Invalid image"

    let mutable exceptions = HashSet<int * int>()

    for y = 0 to image.Length - 1 do
        for x = 0 to image[0].Length - 1 do
            if image[y][x] = '#' then
                exceptions.Add(x, y) |> ignore

    let mutable background = false

    for _ = 1 to steps do
        let nextBackground = algorithm[if background then 511 else 0] = '#'
        let next = HashSet<int * int>()

        if exceptions.Count > 0 then
            let xmin, xmax =
                (exceptions |> Seq.map fst |> Seq.min) - 1, (exceptions |> Seq.map fst |> Seq.max) + 1

            let ymin, ymax =
                (exceptions |> Seq.map snd |> Seq.min) - 1, (exceptions |> Seq.map snd |> Seq.max) + 1

            for y = ymin to ymax do
                for x = xmin to xmax do
                    let mutable index = 0

                    for dy = -1 to 1 do
                        for dx = -1 to 1 do
                            index <-
                                index * 2
                                + (if background <> exceptions.Contains(x + dx, y + dy) then
                                       1
                                   else
                                       0)

                    if (algorithm[index] = '#') <> nextBackground then
                        next.Add(x, y) |> ignore

        exceptions <- next
        background <- nextBackground

    require (not background) "The final image has infinitely many lit pixels"
    bigint exceptions.Count

let day20 input part =
    enhance input (if part = 1 then 2 else 50) |> string

let day21 input part =
    let rows = lines input
    require (rows.Length = 2) "Expected two players"

    let positions =
        rows
        |> Array.mapi (fun i l ->
            let m = Regex.Match(l, sprintf "^Player %d starting position: (\\d+)$" (i + 1))
            require m.Success "Invalid player"
            let p = int m.Groups[1].Value
            require (p >= 1 && p <= 10) "Invalid starting position"
            p)

    if part = 1 then
        let scores = [| 0; 0 |]
        let mutable die = 0
        let mutable rolls = 0
        let mutable player = 0

        while scores |> Array.forall (fun s -> s < 1000) do
            let mutable move = 0

            for _ = 1 to 3 do
                die <- die % 100 + 1
                move <- move + die
                rolls <- rolls + 1

            positions[player] <- (positions[player] + move - 1) % 10 + 1
            scores[player] <- scores[player] + positions[player]
            player <- 1 - player

        string (int64 (Array.min scores) * int64 rolls)
    else
        let cache = Dictionary<int * int * int * int, bigint * bigint>()
        let multiplicities = [| 1I; 3I; 6I; 7I; 6I; 3I; 1I |]

        let rec wins a b sa sb =
            if sb >= 21 then
                0I, 1I
            else
                let key = a, b, sa, sb

                match cache.TryGetValue key with
                | true, result -> result
                | _ ->
                    let mutable wa = 0I
                    let mutable wb = 0I

                    for roll = 3 to 9 do
                        let next = (a + roll - 1) % 10 + 1
                        let childB, childA = wins b next sb (sa + next)
                        wa <- wa + childA * multiplicities[roll - 3]
                        wb <- wb + childB * multiplicities[roll - 3]

                    cache[key] <- wa, wb
                    wa, wb

        let a, b = wins positions[0] positions[1] 0 0
        string (max a b)

[<Struct>]
type Cuboid =
    { X0: int64
      X1: int64
      Y0: int64
      Y1: int64
      Z0: int64
      Z1: int64 }

let intersect a b =
    let c =
        { X0 = max a.X0 b.X0
          X1 = min a.X1 b.X1
          Y0 = max a.Y0 b.Y0
          Y1 = min a.Y1 b.Y1
          Z0 = max a.Z0 b.Z0
          Z1 = min a.Z1 b.Z1 }

    if c.X0 <= c.X1 && c.Y0 <= c.Y1 && c.Z0 <= c.Z1 then
        Some c
    else
        None

let day22 input part =
    let terms = Dictionary<Cuboid, bigint>()

    let add (dict: Dictionary<Cuboid, bigint>) region change =
        let previous =
            match dict.TryGetValue region with
            | true, n -> n
            | _ -> 0I

        dict[region] <- previous + change

        if dict[region] = 0I then
            dict.Remove region |> ignore

    for line in lines input do
        let m =
            Regex.Match(line, @"^(on|off) x=(-?\d+)\.\.(-?\d+),y=(-?\d+)\.\.(-?\d+),z=(-?\d+)\.\.(-?\d+)$")

        require m.Success "Invalid reboot instruction"
        let n = m.Groups |> Seq.skip 2 |> Seq.map (fun g -> int64 g.Value) |> Seq.toArray

        let cube =
            { X0 = n[0]
              X1 = n[1]
              Y0 = n[2]
              Y1 = n[3]
              Z0 = n[4]
              Z1 = n[5] }

        require (cube.X0 <= cube.X1 && cube.Y0 <= cube.Y1 && cube.Z0 <= cube.Z1) "Reversed cuboid bounds"

        let clipped =
            if part = 1 then
                intersect
                    cube
                    { X0 = -50L
                      X1 = 50L
                      Y0 = -50L
                      Y1 = 50L
                      Z0 = -50L
                      Z1 = 50L }
            else
                Some cube

        match clipped with
        | None -> ()
        | Some current ->
            let changes = Dictionary<Cuboid, bigint>()

            for KeyValue(other, sign) in terms do
                match intersect other current with
                | Some overlap -> add changes overlap (-sign)
                | None -> ()

            if m.Groups[1].Value = "on" then
                add changes current 1I

            for KeyValue(region, change) in changes do
                add terms region change

    terms
    |> Seq.sumBy (fun (KeyValue(c, sign)) ->
        (bigint c.X1 - bigint c.X0 + 1I)
        * (bigint c.Y1 - bigint c.Y0 + 1I)
        * (bigint c.Z1 - bigint c.Z0 + 1I)
        * sign)
    |> string
