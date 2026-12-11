#load "../../common/md5.fsx"

open System
open System.IO
open System.Collections.Generic

let solve (code: string) longest =
    if
        code.Length = 0
        || (code |> Seq.exists (fun c -> int c > 127 || Char.IsWhiteSpace c))
    then
        failwith "Invalid passcode"

    let q = Queue<int * int * string>()
    q.Enqueue(0, 0, "")
    let mutable answer = None

    while q.Count > 0 && (longest || answer.IsNone) do
        let x, y, path = q.Dequeue()

        if x = 3 && y = 3 then
            answer <- Some(if longest then string path.Length else path)
        else
            let hash = Md5.hex (code + path)

            for i, (dx, dy, c) in [| 0, -1, "U"; 0, 1, "D"; -1, 0, "L"; 1, 0, "R" |] |> Array.indexed do
                let xx, yy = x + dx, y + dy

                if hash[i] >= 'b' && hash[i] <= 'f' && xx >= 0 && xx < 4 && yy >= 0 && yy < 4 then
                    q.Enqueue(xx, yy, path + c)

    answer |> Option.defaultWith (fun () -> failwith "No route to vault")

assert (solve "ihgpwlah" false = "DDRRRD")
assert (solve "ihgpwlah" true = "370")
printfn "F#: %s" (solve (File.ReadAllText("../input.txt").Trim()) false)
