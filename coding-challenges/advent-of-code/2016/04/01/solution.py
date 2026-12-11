from pathlib import Path
import re


def solve(source, part):
    total = 0
    found = None
    for line in source.strip().splitlines():
        m = re.fullmatch(r"([a-z-]+)-([0-9]+)\[([a-z]{5})\]", line)
        if not m:
            raise ValueError("invalid room")
        name, sector, checksum = m.groups()
        sector = int(sector)
        letters = name.replace("-", "")
        expected = "".join(
            sorted(set(letters), key=lambda c: (-letters.count(c), c))[:5]
        )
        if expected != checksum:
            continue
        total += sector
        decoded = "".join(
            " " if c == "-" else chr((ord(c) - 97 + sector) % 26 + 97) for c in name
        )
        if decoded == "northpole object storage":
            found = sector
    if part == 2 and found is None:
        raise ValueError("northpole room missing")
    return str(total if part == 1 else found)


assert (
    solve(
        "aaaaa-bbb-z-y-x-123[abxyz]\na-b-c-d-e-f-g-h-987[abcde]\nnot-a-real-room-404[oarel]\ntotally-real-room-200[decoy]\nmnqsgonkd-naidbs-rsnqzfd-1[ndsqa]",
        1,
    )
    == "1515"
)
print("Python: " + solve(Path("../input.txt").read_text(), 1))
