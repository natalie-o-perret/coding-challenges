open System.Text.RegularExpressions

let solve (text: string) part =
    text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')
    |> Array.sumBy (fun line ->
        let m = Regex.Match(line, "^([0-9]+)-([0-9]+) ([a-z]): ([a-z]+)$")

        if not m.Success then
            failwith "invalid policy"

        let lo, hi = int m.Groups[1].Value, int m.Groups[2].Value
        let c, p = m.Groups[3].Value[0], m.Groups[4].Value

        if lo < 1 || lo > hi || (part = 2 && hi > p.Length) then
            failwith "invalid policy bounds"

        let valid =
            if part = 1 then
                let n = Seq.filter ((=) c) p |> Seq.length
                lo <= n && n <= hi
            else
                (p[lo - 1] = c) <> (p[hi - 1] = c)

        if valid then 1I else 0I)
