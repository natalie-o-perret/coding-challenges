import re
from pathlib import Path


def parse(text):
    sections = text.strip().replace("\r\n", "\n").split("\n\n")
    if len(sections) != 2 or not re.fullmatch(r"[A-Za-z0-9]+", sections[1]):
        raise ValueError("Expected rules, a blank line, and one molecule")
    rules = []
    for line in sections[0].split("\n"):
        match = re.fullmatch(r"([A-Za-z0-9]+) => ([A-Za-z0-9]+)", line)
        if not match:
            raise ValueError("Invalid replacement rule")
        rules.append(match.groups())
    return rules, sections[1]


def solve(text):
    rules, target = parse(text)
    return len(
        {
            target[:i] + right + target[i + len(left) :]
            for left, right in rules
            for i in range(len(target) - len(left) + 1)
            if target.startswith(left, i)
        }
    )


SAMPLE = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n"
assert solve(SAMPLE + "HOH") == 4
assert solve(SAMPLE + "HOHOHO") == 7
assert solve("H => OO\n\nH2O") == 1
assert solve("e => He\nH => HO\n\nHOe") == 2
assert solve("H => O\n\nHeH") == 2
assert solve("AA => B\n\nAAA") == 2
assert solve("H => H\nH => H\n\nHH") == 1
for invalid in ["H => HO\nHOH", "H => H!\n\nH", "H => O\n\nH\nO", " => O\n\nH"]:
    try:
        parse(invalid)
    except ValueError:
        pass
    else:
        raise AssertionError("Invalid input accepted")

print(f"Python: {solve(Path('../input.txt').read_text())}")
