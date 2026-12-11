module Day21

open System.Numerics

let rational (n: bigint) (d: bigint) =
    if d = 0I then
        failwith "Division by zero"

    let n, d = if d < 0I then -n, -d else n, d
    let g = BigInteger.GreatestCommonDivisor(n, d)
    n / g, d / g

let add (a, b) (c, d) = rational (a * d + c * b) (b * d)
let sub (a, b) (c, d) = rational (a * d - c * b) (b * d)
let mul (a, b) (c, d) = rational (a * c) (b * d)
let div (a, b) (c, d) = rational (a * d) (b * c)

let solve (input: string) part =
    let nodes =
        input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun l -> let p = l.Split(": ", 2, System.StringSplitOptions.None) in p[0], p[1].Trim().Split(' '))
        |> dict

    let apply op a b =
        match op with
        | "+" -> add a b
        | "-" -> sub a b
        | "*" -> mul a b
        | "/" -> div a b
        | _ -> failwith "Invalid operation"

    let rec eval name human =
        if name = "humn" && Option.isSome human then
            Option.get human
        else
            let p = nodes[name]

            if p.Length = 1 then
                rational (BigInteger.Parse p[0]) 1I
            else
                apply p[1] (eval p[0] human) (eval p[2] human)

    let rec depends name =
        name = "humn"
        || (let p = nodes[name] in p.Length = 3 && (depends p[0] || depends p[2]))

    let rec invert name target =
        if name = "humn" then
            target
        else
            let p = nodes[name]
            let left, right = depends p[0], depends p[2]

            if left = right then
                failwith "Inversion needs one dependent operand"

            let c = eval p[if left then 2 else 0] None

            let next =
                match p[1] with
                | "+" -> sub target c
                | "-" -> if left then add target c else sub c target
                | "*" -> div target c
                | "/" -> if left then mul target c else div c target
                | _ -> failwith "Invalid operation"

            invert p[if left then 0 else 2] next

    let result =
        if part = 1 then
            eval "root" None
        else
            let root = nodes["root"]
            let left = depends root[0]

            if left = depends root[2] then
                failwith "Root needs one dependent side"

            let candidate =
                invert root[if left then 0 else 2] (eval root[if left then 2 else 0] None)

            if eval root[0] (Some candidate) <> eval root[2] (Some candidate) then
                failwith "Invalid candidate"

            candidate

    if snd result <> 1I then
        failwith "Answer is not integral"

    fst result
