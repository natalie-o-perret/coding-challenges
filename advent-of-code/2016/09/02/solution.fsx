open System
open System.IO

let solve (source: string) recursive =
    let text = source |> Seq.filter (Char.IsWhiteSpace >> not) |> Seq.toArray |> String

    let rec length start finish =
        let mutable total = 0L
        let mutable i = start

        while i < finish do
            if text[i] <> '(' then
                total <- total + 1L
                i <- i + 1
            else
                let close = text.IndexOf(')', i, finish - i)

                if close < 0 then
                    invalidArg "source" "Invalid marker"

                let fields = text.Substring(i + 1, close - i - 1).Split('x')

                if fields.Length <> 2 then
                    invalidArg "source" "Invalid marker"

                let size, count = int fields[0], int64 fields[1]
                let next = close + 1 + size

                if size < 0 || count < 0L || next > finish then
                    invalidArg "source" "Invalid marker"

                total <-
                    Checked.(+) total (Checked.(*) count (if recursive then length (close + 1) next else int64 size))

                i <- next

        total

    length 0 text.Length

assert (solve "X(8x2)(3x3)ABCY" false = 18L)
assert (solve "X(8x2)(3x3)ABCY" true = 20L)

solve (File.ReadAllText "../input.txt") (Path.GetFileName(Environment.CurrentDirectory) = "02")
|> printfn "F#: %d"
