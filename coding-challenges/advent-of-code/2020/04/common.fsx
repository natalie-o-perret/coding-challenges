open System.Text.RegularExpressions

let solve (text: string) part =
    let required = set [ "byr"; "iyr"; "eyr"; "hgt"; "hcl"; "ecl"; "pid" ]

    let year (s: string) lo hi =
        Regex.IsMatch(s, "^[0-9]{4}$") && int s >= lo && int s <= hi

    let valid (p: Map<string, string>) =
        let h = Regex.Match(p["hgt"], "^([0-9]+)(cm|in)$")

        let height =
            if not h.Success then
                false
            else
                let n = bigint.Parse h.Groups[1].Value

                if h.Groups[2].Value = "cm" then
                    n >= 150I && n <= 193I
                else
                    n >= 59I && n <= 76I

        year p["byr"] 1920 2002
        && year p["iyr"] 2010 2020
        && year p["eyr"] 2020 2030
        && height
        && Regex.IsMatch(p["hcl"], "^#[0-9a-f]{6}$")
        && Set.contains p["ecl"] (set [ "amb"; "blu"; "brn"; "gry"; "grn"; "hzl"; "oth" ])
        && Regex.IsMatch(p["pid"], "^[0-9]{9}$")

    Regex.Split(text.Replace("\r\n", "\n").Trim(), "\n\\s*\n")
    |> Array.sumBy (fun block ->
        let fields =
            Regex.Split(block.Trim(), "\\s+")
            |> Array.filter ((<>) "")
            |> Array.fold
                (fun (p: Map<string, string>) token ->
                    match token.Split(':') with
                    | [| k; v |] when v <> "" && (required.Contains k || k = "cid") && not (p.ContainsKey k) ->
                        p.Add(k, v)
                    | _ -> failwith "invalid or duplicate field")
                Map.empty

        if
            Set.isSubset required (fields |> Map.keys |> Set.ofSeq)
            && (part = 1 || valid fields)
        then
            1I
        else
            0I)
