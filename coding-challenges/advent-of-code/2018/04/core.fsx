module Core

open System
open System.Globalization
open System.Text.RegularExpressions

let sample =
    "[1518-11-03 00:09] wakes up\n[1518-11-01 00:00] Guard #10 begins shift\n[1518-11-01 00:05] falls asleep\n[1518-11-01 00:07] wakes up\n[1518-11-02 00:00] Guard #99 begins shift\n[1518-11-02 00:08] falls asleep\n[1518-11-02 00:09] wakes up\n[1518-11-03 00:00] Guard #99 begins shift\n[1518-11-03 00:08] falls asleep"

let solve (source: string) part =
    let events =
        source.Split('\n')
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun line ->
            let m =
                Regex.Match(line.Trim(), @"^\[([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2})\] (.+)$")

            if not m.Success then
                failwith "Invalid event"

            DateTime.ParseExact(m.Groups.[1].Value, "yyyy-MM-dd HH:mm", CultureInfo.InvariantCulture),
            m.Groups.[2].Value)
        |> Array.sort

    if
        events.Length = 0
        || (events |> Array.map fst |> Array.distinct).Length <> events.Length
    then
        failwith "Expected distinct timestamps"

    let counts = Collections.Generic.SortedDictionary<int64, int64 array>()
    let mutable guard = 0L
    let mutable asleep: DateTime option = None

    for time, event in events do
        let m = Regex.Match(event, @"^Guard #([0-9]+) begins shift$")

        if m.Success then
            let id = int64 m.Groups.[1].Value

            if asleep.IsSome || id <= 0L || id > 1000000000L then
                failwith "Invalid shift transition"

            guard <- id

            if not (counts.ContainsKey guard) then
                counts.[guard] <- Array.zeroCreate 60
        elif event = "falls asleep" then
            if guard = 0L || asleep.IsSome || time.Hour <> 0 then
                failwith "Invalid sleep transition"

            asleep <- Some time
        elif event = "wakes up" then
            match asleep with
            | Some start when time.Hour = 0 && time.Date = start.Date ->
                for minute in start.Minute .. time.Minute - 1 do
                    counts.[guard].[minute] <- counts.[guard].[minute] + 1L

                asleep <- None
            | _ -> failwith "Invalid wake transition"
        else
            failwith "Invalid event"

    if asleep.IsSome then
        failwith "Unfinished sleep"

    if part = 1 then
        let entry = counts |> Seq.minBy (fun kv -> -(Array.sum kv.Value), kv.Key)
        let minute = [ 0..59 ] |> List.minBy (fun m -> -entry.Value.[m], m)
        entry.Key * int64 minute
    else
        let _, g, m =
            seq {
                for kv in counts do
                    for m in 0..59 do
                        yield -kv.Value.[m], kv.Key, m
            }
            |> Seq.min

        g * int64 m
