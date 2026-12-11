open System
open System.IO
open System.Text.RegularExpressions
open System.Collections.Generic

let solve (source: string) transfer =
    let nodes = ResizeArray<int * int * int64 * int64>()

    for raw in source.Split('\n') do
        let line = raw.Trim()

        if
            line <> ""
            && not (line.StartsWith "root@")
            && not (line.StartsWith "Filesystem")
        then
            let m =
                Regex.Match(line, @"^/dev/grid/node-x(\d+)-y(\d+)\s+(\d+)T\s+(\d+)T\s+(\d+)T\s+(\d+)%$")

            if not m.Success then
                failwith "Invalid node"

            let x, y = int m.Groups[1].Value, int m.Groups[2].Value

            let size, used, avail, percent =
                int64 m.Groups[3].Value, int64 m.Groups[4].Value, int64 m.Groups[5].Value, int64 m.Groups[6].Value

            if
                size <= 0L
                || used > size
                || avail <> size - used
                || percent > 100L
                || (nodes |> Seq.exists (fun (xx, yy, _, _) -> xx = x && yy = y))
            then
                failwith "Invalid capacity or duplicate node"

            nodes.Add(x, y, size, used)

    let nodes = nodes.ToArray()
    let n = nodes.Length
    let indices = [| 0 .. n - 1 |]

    let target =
        indices |> Array.find (fun i -> let x, y, _, _ = nodes[i] in x = 0 && y = 0)

    let sizes = nodes |> Array.map (fun (_, _, s, _) -> s)
    let initial = nodes |> Array.map (fun (_, _, _, u) -> u)

    if not transfer then
        seq {
            for a in indices do
                for b in indices do
                    if a <> b && initial[a] > 0L && initial[a] <= sizes[b] - initial[b] then
                        yield 1
        }
        |> Seq.sum
    else
        let goal =
            indices
            |> Array.filter (fun i -> let _, y, _, _ = nodes[i] in y = 0)
            |> Array.maxBy (fun i -> let x, _, _, _ = nodes[i] in x)

        if initial[goal] = 0L then
            failwith "Empty goal node"

        let adjacent =
            indices
            |> Array.map (fun a ->
                indices
                |> Array.filter (fun b ->
                    let x, y, _, _ = nodes[a] in
                    let xx, yy, _, _ = nodes[b] in
                    abs (int64 x - int64 xx) + abs (int64 y - int64 yy) = 1L))

        let floor = Array.min sizes
        let isOpen = initial |> Array.map (fun u -> u <= floor)
        let empty = indices |> Array.filter (fun i -> initial[i] = 0L)

        let positive =
            indices
            |> Array.filter (fun i -> isOpen[i] && initial[i] > 0L)
            |> Array.map (fun i -> initial[i])
            |> Array.sort

        let maxSize =
            indices
            |> Array.filter (fun i -> isOpen[i])
            |> Array.map (fun i -> sizes[i])
            |> Array.append [| 0L |]
            |> Array.max

        let fast =
            empty.Length = 1
            && isOpen[goal]
            && isOpen[target]
            && positive.Length > 0
            && (positive.Length < 2 || positive[0] > maxSize - positive[1])
            && (indices
                |> Array.filter (fun i -> not isOpen[i])
                |> Array.forall (fun w ->
                    initial[w] > maxSize
                    && sizes[w] - initial[w] < positive[0]
                    && (adjacent[w]
                        |> Array.filter (fun v -> not isOpen[v])
                        |> Array.forall (fun v -> initial[w] > sizes[v] - initial[v]))))

        let mutable answer = None

        if fast then
            let q = Queue<int * int * int>()
            let seen = HashSet<int * int>()
            q.Enqueue(empty[0], goal, 0)
            seen.Add(empty[0], goal) |> ignore

            while q.Count > 0 && answer.IsNone do
                let hole, g, d = q.Dequeue()

                if g = target then
                    answer <- Some d
                else
                    for a in adjacent[hole] do
                        if isOpen[a] then
                            let gg = if a = g then hole else g

                            if seen.Add(a, gg) then
                                q.Enqueue(a, gg, d + 1)
        else
            let q = Queue<int64 array * int * int>()
            let seen = HashSet<int64 array * int>(HashIdentity.Structural)
            q.Enqueue(initial, goal, 0)
            seen.Add(initial, goal) |> ignore

            while q.Count > 0 && answer.IsNone do
                let used, g, d = q.Dequeue()

                if g = target then
                    answer <- Some d
                else
                    for a in indices do
                        if used[a] > 0L then
                            for b in adjacent[a] do
                                if used[a] <= sizes[b] - used[b] then
                                    let next = Array.copy used
                                    next[b] <- next[b] + next[a]
                                    next[a] <- 0L
                                    let gg = if a = g then b else g

                                    if seen.Add(next, gg) then
                                        q.Enqueue(next, gg, d + 1)

        answer
        |> Option.defaultWith (fun () -> failwith "Goal data cannot reach origin")

let sample =
    "/dev/grid/node-x0-y0 10T 0T 10T 0%\n/dev/grid/node-x1-y0 10T 6T 4T 60%"

assert (solve sample false = 1 && solve sample true = 1)
assert (solve "/dev/grid/node-x0-y0 10T 3T 7T 30%\n/dev/grid/node-x1-y0 10T 6T 4T 60%" true = 1)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt") false)
