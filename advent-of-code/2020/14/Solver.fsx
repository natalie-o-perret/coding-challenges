open System
open System.Text.RegularExpressions
open System.Collections.Generic

let solve (source: string) part =
    let mutable mask = ""
    let memory = Dictionary<uint64, uint64>()
    let writes = ResizeArray<uint64 * uint64 * uint64>()

    for line in source.Trim().Replace("\r\n", "\n").Split('\n') do
        if Regex.IsMatch(line, "^mask = [X01]{36}$") then
            mask <- line[7..]
        else
            let m = Regex.Match(line, @"^mem\[([0-9]+)\] = ([0-9]+)$")

            if not m.Success || mask = "" then
                invalidArg "source" "Invalid docking instruction"

            let address, value = uint64 m.Groups[1].Value, uint64 m.Groups[2].Value

            if address >= (1UL <<< 36) || value >= (1UL <<< 36) then
                invalidArg "source" "Value exceeds 36 bits"

            let bits predicate =
                mask
                |> Seq.fold (fun n c -> (n <<< 1) ||| (if predicate c then 1UL else 0UL)) 0UL

            let ones, fixedBits, keep = bits ((=) '1'), bits ((<>) 'X'), bits ((<>) '0')

            if part = 1 then
                memory[address] <- (value &&& keep) ||| ones
            else
                writes.Add(fixedBits, (address ||| ones) &&& fixedBits, value)

    if mask = "" then
        invalidArg "source" "Missing mask"

    if part = 1 then
        memory.Values |> Seq.sumBy bigint
    else
        let volume (f: uint64) =
            1I <<< (36 - System.Numerics.BitOperations.PopCount f)

        let covered = Dictionary<uint64 * uint64, bigint>()
        let mutable total = 0I

        for fixedBits, bits, value in Seq.rev writes do
            let mutable size = volume fixedBits
            let updates = Dictionary<uint64 * uint64, bigint>()
            updates[(fixedBits, bits)] <- 1I

            for KeyValue((f, b), sign) in covered do
                if ((bits ^^^ b) &&& fixedBits &&& f) = 0UL then
                    let cube = fixedBits ||| f, bits ||| b
                    size <- size - sign * volume (fst cube)

                    let old =
                        match updates.TryGetValue cube with
                        | true, v -> v
                        | _ -> 0I

                    updates[cube] <- old - sign

            total <- total + bigint value * size

            for KeyValue(cube, sign) in updates do
                let old =
                    match covered.TryGetValue cube with
                    | true, v -> v
                    | _ -> 0I

                if old + sign = 0I then
                    covered.Remove cube |> ignore
                else
                    covered[cube] <- old + sign

        total

assert (solve "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXX1XXXX0X\nmem[8] = 11\nmem[7] = 101\nmem[8] = 0" 1 = 165I)

assert
    (solve
        "mask = 000000000000000000000000000000X1001X\nmem[42] = 100\nmask = 00000000000000000000000000000000X0XX\nmem[26] = 1"
        2 = 208I)

assert (solve "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX\nmem[0] = 2" 2 = 137438953472I)
