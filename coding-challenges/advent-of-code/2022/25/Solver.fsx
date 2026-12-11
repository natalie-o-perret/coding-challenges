module Day25

let solve (input: string) part =
    let mutable sum =
        input.Split(
            '\n',
            System.StringSplitOptions.RemoveEmptyEntries
            ||| System.StringSplitOptions.TrimEntries
        )
        |> Array.sumBy (
            Seq.fold
                (fun n c ->
                    n * 5I
                    + (match c with
                       | '2' -> 2I
                       | '1' -> 1I
                       | '0' -> 0I
                       | '-' -> -1I
                       | '=' -> -2I
                       | _ -> failwith "Invalid SNAFU digit"))
                0I
        )

    let digits = ResizeArray<char>()

    if sum = 0I then
        digits.Add '0'

    while sum <> 0I do
        let r = int ((sum % 5I + 5I) % 5I)
        let d = if r > 2 then r - 5 else r

        digits.Add(
            match d with
            | -2 -> '='
            | -1 -> '-'
            | _ -> char (int '0' + d)
        )

        sum <- (sum - bigint d) / 5I

    digits |> Seq.rev |> Seq.toArray |> System.String
