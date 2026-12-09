def solve(source, part):
    x, cycle, signal, pixels = 1, 0, 0, []
    for line in source.splitlines():
        words = line.split()
        assert words == ["noop"] or len(words) == 2 and words[0] == "addx"
        for _ in range(1 if words[0] == "noop" else 2):
            pixels.append("#" if abs(cycle % 40 - x) <= 1 else ".")
            cycle += 1
            if cycle <= 220 and (cycle - 20) % 40 == 0:
                signal += cycle * x
        if words[0] == "addx":
            x += int(words[1])
    return (
        signal
        if part == 1
        else "\n".join("".join(pixels[i : i + 40]) for i in range(0, len(pixels), 40))
    )
