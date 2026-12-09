module Device

open System
open System.Collections.Generic
open System.Text.RegularExpressions

let ops =
    "addr addi mulr muli banr bani borr bori setr seti gtir gtri gtrr eqir eqri eqrr".Split ' '

let ra o =
    o <= 8 || o = 11 || o = 12 || o = 14 || o = 15

let rb o =
    List.contains o [ 0; 2; 4; 6; 10; 12; 13; 15 ]

let require b =
    if not b then
        invalidArg "source" "Invalid device input"

let apply (o, a: int64, b: int64, c) (r: int64 array) =
    let valid x = x >= 0L && x < int64 r.Length

    if
        o < 0
        || o > 15
        || not (valid (int64 c))
        || (ra o && not (valid a))
        || (rb o && not (valid b))
    then
        false
    else
        let x = if ra o then r[int a] else a
        let y = if rb o then r[int b] else b

        r[c] <-
            match o with
            | 0
            | 1 -> Checked.(+) x y
            | 2
            | 3 -> Checked.(*) x y
            | 4
            | 5 -> x &&& y
            | 6
            | 7 -> x ||| y
            | 8
            | 9 -> x
            | 10
            | 11
            | 12 -> if x > y then 1L else 0L
            | _ -> if x = y then 1L else 0L

        true

let nums (s: string) =
    let pattern =
        if s.StartsWith "Before:" || s.StartsWith "After:" then
            @"^(?:Before|After):\s*\[\s*-?\d+\s*,\s*-?\d+\s*,\s*-?\d+\s*,\s*-?\d+\s*\]$"
        else
            @"^\s*-?\d+\s+-?\d+\s+-?\d+\s+-?\d+\s*$"

    require (Regex.IsMatch(s, pattern))
    Regex.Matches(s, "-?\\d+") |> Seq.map (fun m -> int64 m.Value) |> Seq.toArray

let mapping (m: int array) =
    let answers = ResizeArray<int array>()
    let a = Array.create 16 -1

    let rec search used =
        if answers.Count < 2 then
            let todo =
                [ 0..15 ]
                |> List.filter (fun i -> a[i] < 0)
                |> List.sortBy (fun i -> System.Numerics.BitOperations.PopCount(uint32 (m[i] &&& ~~~used)))

            match todo with
            | [] -> answers.Add(Array.copy a)
            | i :: _ ->
                for op in 0..15 do
                    let bit = 1 <<< op

                    if m[i] &&& bit <> 0 && used &&& bit = 0 then
                        a[i] <- op
                        search (used ||| bit)
                        a[i] <- -1

    search 0
    require (answers.Count = 1)
    answers[0]

let day16 (s: string) part =
    let lines = s.Split '\n' |> Array.map _.Trim() |> Array.filter ((<>) "")
    let masks = Array.create 16 65535
    let program = ResizeArray<_>()
    let mutable count = 0L
    let mutable i = 0

    while i < lines.Length do
        if lines[i].StartsWith "Before:" then
            require (i + 2 < lines.Length && not (lines[i + 1].Contains ':'))
            require (i + 2 < lines.Length && lines[i + 2].StartsWith "After:")
            let before, v, after = nums lines[i], nums lines[i + 1], nums lines[i + 2]

            require (
                before.Length = 4
                && v.Length = 4
                && after.Length = 4
                && v[0] >= 0L
                && v[0] < 16L
                && v[3] >= 0L
                && v[3] < 4L
            )

            let mutable mask = 0

            for op in 0..15 do
                let r = Array.copy before

                if apply (op, v[1], v[2], int v[3]) r && r = after then
                    mask <- mask ||| (1 <<< op)

            if System.Numerics.BitOperations.PopCount(uint32 mask) >= 3 then
                count <- count + 1L

            masks[int v[0]] <- masks[int v[0]] &&& mask
            i <- i + 3
        else
            require (not (lines[i].Contains ':'))
            let v = nums lines[i]
            require (v.Length = 4 && v[0] >= 0L && v[0] < 16L && v[3] >= 0L && v[3] < 4L)
            program.Add(int v[0], v[1], v[2], int v[3])
            i <- i + 1

    if part = 1 then
        count
    else
        let table, r = mapping masks, Array.zeroCreate 4

        for (o, a, b, c) in program do
            require (apply (table[o], a, b, c) r)

        r[0]

let parse (s: string) =
    let lines =
        s.Split '\n'
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun l -> l.Split(([||]: char array), StringSplitOptions.RemoveEmptyEntries))

    require (lines.Length > 0 && lines[0].Length = 2 && lines[0][0] = "#ip")
    let ip = int (lines[0][1])
    require (ip >= 0 && ip < 6)

    let p =
        lines[1..]
        |> Array.map (fun w ->
            require (w.Length = 4)
            let v = (Array.findIndex ((=) w[0]) ops, int64 w[1], int64 w[2], int w[3])
            require (apply v (Array.zeroCreate 6))
            v)

    ip, p

let distinct v =
    List.forall (fun x -> x >= 0 && x < 6) v && List.distinct v = v

let block (p: (int * int64 * int64 * int) array) pc e =
    p[pc .. pc + Array.length e - 1]
    |> Array.map (fun (o, a, b, c) -> o, a, (if o = 8 || o = 9 then 0L else b), c) = e

let accelerate (p: (int * int64 * int64 * int) array) pc ip (r: int64 array) =
    let mutable result = None

    if pc + 15 <= p.Length then
        let (_, _, _, x), (_, _, _, y), (_, _, _, t), (_, _, nb, _), (_, _, _, a) =
            p[pc], p[pc + 1], p[pc + 2], p[pc + 3], p[pc + 6]

        let n, i, k = int nb, int64 ip, int64 pc
        let xx, yy, tt, aa = int64 x, int64 y, int64 t, int64 a

        let e =
            [| 9, 1L, 0L, x
               9, 1L, 0L, y
               2, xx, yy, t
               15, tt, nb, t
               0, tt, i, ip
               1, i, 1L, ip
               0, xx, aa, a
               1, yy, 1L, y
               12, yy, nb, t
               0, i, tt, ip
               9, k + 1L, 0L, ip
               1, xx, 1L, x
               12, xx, nb, t
               0, tt, i, ip
               9, k, 0L, ip |]

        if distinct [ ip; x; y; t; n; a ] && block p pc e && r[n] > 0L then
            let target = r[n]
            let mutable d = 1L

            while d <= target / d do
                if target % d = 0L then
                    r[a] <- Checked.(+) r[a] d

                    if d <> target / d then
                        r[a] <- Checked.(+) r[a] (target / d)

                d <- d + 1L

            r[x] <- Checked.(+) target 1L
            r[y] <- r[x]
            r[t] <- 1L
            r[ip] <- k + 14L
            result <- Some(k + 15L)

    if result.IsNone && pc + 11 <= p.Length then
        let (_, _, _, q), (_, _, _, t), (_, _, nb, _) = p[pc], p[pc + 1], p[pc + 3]
        let n, i, k, qq, tt = int nb, int64 ip, int64 pc, int64 q, int64 t
        let (_, jump, _, _) = p[pc + 10]

        let e =
            [| 9, 0L, 0L, q
               1, qq, 1L, t
               3, tt, 256L, t
               12, tt, nb, t
               0, tt, i, ip
               1, i, 1L, ip
               9, k + 8L, 0L, ip
               1, qq, 1L, q
               9, k, 0L, ip
               8, qq, 0L, n
               9, jump, 0L, ip |]

        if
            distinct [ ip; q; t; n ]
            && block p pc e
            && r[n] >= 0L
            && r[n] <= Int64.MaxValue - 256L
        then
            r[q] <- r[n] / 256L
            r[t] <- 1L
            r[n] <- r[q]
            r[ip] <- jump
            result <- Some(Checked.(+) jump 1L)

    result

let day19 source part =
    let ip, p = parse source
    let r = Array.zeroCreate 6
    r[0] <- int64 (part - 1)
    let mutable pc = 0L

    while pc >= 0L && pc < int64 p.Length do
        r[ip] <- pc

        match accelerate p (int pc) ip r with
        | Some next -> pc <- next
        | None ->
            require (apply p[int pc] r)
            pc <- Checked.(+) r[ip] 1L

    r[0]

let day21 source part =
    let ip, p = parse source
    require (ip <> 0)

    let watches =
        p
        |> Array.indexed
        |> Array.filter (fun (_, (o, a, b, _)) -> o = 15 && (a = 0L) <> (b = 0L))

    require (watches.Length = 1)
    let watch, (_, a, b, flag) = watches[0]
    let other, i = int (if a = 0L then b else a), int64 ip

    require (
        watch + 1 < p.Length
        && flag <> 0
        && flag <> ip
        && (p[watch + 1] = (0, int64 flag, i, ip) || p[watch + 1] = (0, i, int64 flag, ip))
    )

    let exits = HashSet<int64>()
    let mutable exit = int64 watch + 3L

    while exit >= 0L && exit < int64 p.Length do
        let o, a, _, c = p[int exit]
        require (exits.Add exit && o = 9 && c = ip)
        exit <- Checked.(+) a 1L

    for j in 0 .. p.Length - 1 do
        let o, a, b, c = p[j]
        require (c <> 0 && (j = watch || not (ra o && a = 0L || rb o && b = 0L)))

    let r = Array.zeroCreate 6
    let states, values = HashSet<int64 list>(), HashSet<int64>()
    let mutable pc = 0L
    let mutable last = None
    let mutable result = None

    while result.IsNone && pc >= 0L && pc < int64 p.Length do
        r[ip] <- pc

        if pc = int64 watch then
            if not (states.Add(Array.toList r)) then
                require last.IsSome
                result <- last
            else
                if r[other] >= 0L && values.Add r[other] && (last.IsNone || part = 2) then
                    last <- Some r[other]

                r[flag] <- 0L
                pc <- pc + 1L
        else
            match accelerate p (int pc) ip r with
            | Some next -> pc <- next
            | None ->
                require (apply p[int pc] r)
                pc <- Checked.(+) r[ip] 1L

    result
    |> Option.defaultWith (fun () -> failwith "False continuation must reach a repeating checkpoint state")

let solve source day part =
    match day with
    | 16 -> day16 source part
    | 19 -> day19 source part
    | 21 -> day21 source part
    | _ -> failwith "day"

let selfTest () =
    let divisor =
        "#ip 5\nseti 6 0 4\nseti 1 0 1\nseti 1 0 2\nmulr 1 2 3\neqrr 3 4 3\naddr 3 5 5\naddi 5 1 5\naddr 1 0 0\naddi 2 1 2\ngtrr 2 4 3\naddr 5 3 5\nseti 2 0 5\naddi 1 1 1\ngtrr 1 4 3\naddr 3 5 5\nseti 1 0 5\naddi 0 1000 0\nseti 99 0 5"

    assert (day19 divisor 2 = 1013L)

    let division =
        "#ip 5\nseti 1000000000000 0 1\nseti 0 0 2\naddi 2 1 3\nmuli 3 256 3\ngtrr 3 1 3\naddr 3 5 5\naddi 5 1 5\nseti 9 0 5\naddi 2 1 2\nseti 1 0 5\nsetr 2 0 1\nseti 11 0 5\neqrr 1 0 3\naddr 3 5 5\nseti 0 0 5"

    assert (day21 division 1 = 3906250000L && day21 division 2 = 0L)
    assert (day16 "Before: [3, 2, 1, 1]\n9 2 1 2\nAfter: [3, 2, 2, 1]" 1 = 1L)
    assert (mapping (Array.init 16 (fun i -> if i = 1 then 3 else 1 <<< i)) = [| 0..15 |])
    assert (day19 "#ip 5\naddi 0 7 0\nseti 99 0 5" 2 = 8L)
    let s = "#ip 5\naddi 1 1 1\nbani 1 3 1\neqrr 1 0 2\naddr 2 5 5\nseti -1 0 5"
    assert (day21 s 1 = 1L && day21 s 2 = 0L)

    let duplicate =
        "#ip 5\nseti 0 0 2\nseti 1 0 1\ngtri 2 1 3\naddr 1 3 1\neqrr 1 0 3\naddr 3 5 5\nseti 7 0 5\nseti 99 0 5\naddi 2 1 2\ngtri 2 2 3\naddr 3 5 5\nseti 0 0 5\nseti 0 0 2\nseti 0 0 5"

    assert (day21 duplicate 1 = 1L && day21 duplicate 2 = 2L)
