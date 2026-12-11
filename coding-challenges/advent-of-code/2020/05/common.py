def solve(text, part):
    seats = []
    for line in text.splitlines():
        if len(line) != 10 or set(line[:7]) - {"F", "B"} or set(line[7:]) - {"L", "R"}:
            raise ValueError("invalid boarding pass")
        seats.append(int("".join("1" if c in "BR" else "0" for c in line), 2))
    if not seats or len(set(seats)) != len(seats):
        raise ValueError("empty or duplicate boarding passes")
    if part == 1:
        return max(seats)
    occupied = set(seats)
    candidates = [
        s
        for s in range(min(seats) + 1, max(seats))
        if s not in occupied and s - 1 in occupied and s + 1 in occupied
    ]
    if len(candidates) != 1:
        raise ValueError("expected one interior missing seat")
    return candidates[0]
