open System.IO

let isNice (s: string) =
    let vowels = s |> Seq.filter (fun c -> "aeiou".Contains(c)) |> Seq.length
    let hasDouble = s |> Seq.pairwise |> Seq.exists (fun (a, b) -> a = b)

    let hasForbidden =
        [ "ab"; "cd"; "pq"; "xy" ] |> List.exists (fun pair -> s.Contains(pair))

    vowels >= 3 && hasDouble && not hasForbidden

assert (isNice "ugknbfddgicrmopn")
assert (isNice "aaa")
assert (not (isNice "jchzalrnumimnmhp"))
assert (not (isNice "haegwjzuvuyypxyu"))
assert (not (isNice "dvszwmarrgswjxmb"))
assert (not (isNice ""))
assert (not (isNice "a"))
assert (not (isNice "aa"))
assert (not (isNice "aei"))
assert (isNice "aeixx")
assert (not (isNice "aaab"))
assert (not (isNice "aaacd"))
assert (not (isNice "aaapq"))
assert (not (isNice "aaaxy"))

Path.Combine("..", "input.txt")
|> File.ReadAllLines
|> Array.filter isNice
|> Array.length
|> printfn "F#: %d"
