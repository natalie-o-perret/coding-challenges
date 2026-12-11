from collections import deque
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "common"))
from md5 import hex_md5


def solve(salt, rounds, needed):
    salt = salt.strip()
    assert salt and rounds > 0 and needed > 0

    def digest(index):
        value = salt + str(index)
        for _ in range(rounds):
            value = hex_md5(value)
        triple, quints = None, set()
        for i in range(len(value) - 2):
            if triple is None and value[i] == value[i + 1] == value[i + 2]:
                triple = value[i]
            if i + 4 < len(value) and len(set(value[i : i + 5])) == 1:
                quints.add(value[i])
        return triple, quints

    window = deque(digest(i) for i in range(1001))
    counts = {c: 0 for c in "0123456789abcdef"}
    for _, quints in list(window)[1:]:
        for c in quints:
            counts[c] += 1
    index = found = 0
    while True:
        triple, _ = window[0]
        if triple is not None and counts[triple]:
            found += 1
            if found == needed:
                return index
        window.popleft()
        for c in window[0][1]:
            counts[c] -= 1
        value = digest(index + 1001)
        for c in value[1]:
            counts[c] += 1
        window.append(value)
        index += 1


assert solve("abc", 1, 1) == 39
assert solve("abc", 2017, 1) == 10
print(
    "Python:",
    solve(Path("../input.txt").read_text(), 2017 if Path.cwd().name == "02" else 1, 64),
)
