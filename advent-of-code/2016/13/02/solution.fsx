open System
open System.IO
open System.Collections.Generic
open System.Numerics

let solve favourite target reachable =
    if favourite < 0L then
        invalidArg "favourite" "Negative favourite number"

    let seen = HashSet<int * int>()
    let queue = Queue<int * int * int>()
    seen.Add(1, 1) |> ignore
    queue.Enqueue(1, 1, 0)
    let mutable answer = None

    while queue.Count > 0 && answer.IsNone do
        let x, y, d = queue.Dequeue()

        if not reachable && (x, y) = target then
            answer <- Some d
        elif not reachable || d < 50 then
            for nx, ny in [ x - 1, y; x + 1, y; x, y - 1; x, y + 1 ] do
                if nx >= 0 && ny >= 0 && not (seen.Contains(nx, ny)) then
                    let a, b = int64 nx, int64 ny
                    let n = uint64 (a * a + 3L * a + 2L * a * b + b + b * b + favourite)

                    if BitOperations.PopCount(n) % 2 = 0 then
                        seen.Add(nx, ny) |> ignore
                        queue.Enqueue(nx, ny, d + 1)

    if reachable then
        seen.Count
    else
        answer
        |> Option.defaultWith (fun () -> invalidArg "target" "Unreachable target")

assert (solve 10L (7, 4) false = 11)
assert (solve 10L (7, 4) true = 151)

solve (int64 (File.ReadAllText "../input.txt")) (31, 39) (Path.GetFileName(Environment.CurrentDirectory) = "02")
|> printfn "F#: %d"
