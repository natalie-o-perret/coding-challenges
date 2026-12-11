module Day02

let solve (input: string) part =
    input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries)
    |> Array.sumBy (fun line ->
        let a, b = int line[0] - int 'A', int line[2] - int 'X'

        if a < 0 || a > 2 || b < 0 || b > 2 then
            failwith "Invalid round"

        let move = if part = 1 then b else (a + b + 2) % 3
        move + 1 + ((move - a + 4) % 3) * 3)
