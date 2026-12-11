open System

let solve (text: string) part =
    text.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)
    |> Array.sumBy (fun token ->
        let mass = int64 token

        if mass < 0L then
            failwith "negative mass"

        let mutable fuel = mass / 3L - 2L
        let mutable total = if part = 1 then fuel else max 0L fuel

        while part = 2 && fuel > 0L do
            fuel <- max 0L (fuel / 3L - 2L)
            total <- total + fuel

        total)

let check () =
    solve "12 14 1969 100756" 1 = 34241L
    && solve "12 14 1969 100756" 2 = 51316L
    && solve "0 2" 2 = 0L
    && solve "2" 1 = -2L
