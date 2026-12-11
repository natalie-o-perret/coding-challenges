import re


def solve(source, part):
    writes = []
    memory = {}
    mask = None
    for line in source.strip().splitlines():
        if re.fullmatch(r"mask = [X01]{36}", line):
            mask = line[7:]
        else:
            match = re.fullmatch(r"mem\[([0-9]+)\] = ([0-9]+)", line)
            if match is None or mask is None:
                raise ValueError("Invalid docking instruction")
            address, value = map(int, match.groups())
            if address >= 1 << 36 or value >= 1 << 36:
                raise ValueError("Docking value exceeds 36 bits")
            ones = int(mask.replace("X", "0"), 2)
            if part == 1:
                memory[address] = (value & int(mask.replace("X", "1"), 2)) | ones
            else:
                fixed = int("".join("0" if c == "X" else "1" for c in mask), 2)
                writes.append((fixed, (address | ones) & fixed, value))
    if mask is None:
        raise ValueError("Missing mask")
    if part == 1:
        return sum(memory.values())
    # Reverse writes and inclusion-exclusion avoid enumerating floating addresses.
    covered = {}
    total = 0
    for fixed, bits, value in reversed(writes):
        size = 1 << (36 - fixed.bit_count())
        updates = {(fixed, bits): 1}
        for (f, b), sign in list(covered.items()):
            if (bits ^ b) & fixed & f:
                continue
            intersection = (fixed | f, bits | b)
            size -= sign * (1 << (36 - intersection[0].bit_count()))
            updates[intersection] = updates.get(intersection, 0) - sign
        total += value * size
        for cube, sign in updates.items():
            covered[cube] = covered.get(cube, 0) + sign
            if covered[cube] == 0:
                del covered[cube]
    return total


assert (
    solve(
        "mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXX1XXXX0X\nmem[8] = 11\nmem[7] = 101\nmem[8] = 0",
        1,
    )
    == 165
)
assert (
    solve(
        "mask = 000000000000000000000000000000X1001X\nmem[42] = 100\nmask = 00000000000000000000000000000000X0XX\nmem[26] = 1",
        2,
    )
    == 208
)
assert solve("mask = XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX\nmem[0] = 2", 2) == 2 * 2**36
