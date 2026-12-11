open System.Text.RegularExpressions

let solve (text: string) part =
    Regex.Split(text.Replace("\r\n", "\n").Trim(), "\n\\s*\n")
    |> Array.sumBy (fun block ->
        let people =
            block.Split('\n')
            |> Array.map (fun p ->
                if p = "" || Seq.exists (fun c -> c < 'a' || c > 'z') p then
                    failwith "invalid questionnaire"

                Set.ofSeq p)

        let answers = Array.reduce (if part = 1 then Set.union else Set.intersect) people
        bigint answers.Count)
