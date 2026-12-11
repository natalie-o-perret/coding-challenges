import re
from pathlib import Path

TARGET = {
    "children": 3,
    "cats": 7,
    "samoyeds": 2,
    "pomeranians": 3,
    "akitas": 0,
    "vizslas": 0,
    "goldfish": 5,
    "trees": 3,
    "cars": 2,
    "perfumes": 1,
}


def solve(source, ranged=False):
    matches = []
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(r"Sue ([0-9]+): (.+)", line.strip())
        if not match:
            raise ValueError("Invalid Sue")
        properties = {}
        for field in match[2].split(", "):
            item = re.fullmatch(r"([a-z]+): ([0-9]+)", field)
            if not item or item[1] not in TARGET or item[1] in properties:
                raise ValueError("Invalid property")
            properties[item[1]] = int(item[2])
        if all(
            value > TARGET[key]
            if ranged and key in ("cats", "trees")
            else value < TARGET[key]
            if ranged and key in ("pomeranians", "goldfish")
            else value == TARGET[key]
            for key, value in properties.items()
        ):
            matches.append(int(match[1]))
    if len(matches) != 1:
        raise ValueError("Expected exactly one matching Sue")
    return matches[0]


def self_check():
    sample = "Sue 1: cats: 7, trees: 3, pomeranians: 3\nSue 2: cats: 8, trees: 4, pomeranians: 2"
    assert solve(sample) == 1
    assert solve(sample, True) == 2
    assert solve("Sue 9: cars: 2") == 9
    for invalid in (
        "",
        "Sue 1: cats: 0",
        "Sue 1: unknown: 0",
        "Sue 1: cars: 2\nSue 2: cars: 2",
    ):
        try:
            solve(invalid)
        except ValueError:
            pass
        else:
            raise AssertionError("Invalid or ambiguous input accepted")


if __name__ == "__main__":
    self_check()
    print(f"Python: {solve(Path('../input.txt').read_text(), True)}")
