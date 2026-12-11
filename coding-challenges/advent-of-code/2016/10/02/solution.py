from collections import defaultdict, deque
from pathlib import Path
import re


def solve(text, target=(17, 61)):
    rules, initial = {}, []
    for line in text.strip().splitlines():
        value = re.fullmatch(r"value (\d+) goes to bot (\d+)", line.strip())
        rule = re.fullmatch(
            r"bot (\d+) gives low to (bot|output) (\d+) and high to (bot|output) (\d+)",
            line.strip(),
        )
        if value:
            v, b = map(int, value.groups())
            initial.append((b, v))
        elif rule:
            b, lo, li, hi, hii = rule.groups()
            assert int(b) not in rules
            rules[int(b)] = ((lo, int(li)), (hi, int(hii)))
        else:
            raise ValueError("Invalid bot instruction")
    bots, outputs, ready = defaultdict(list), {}, deque()

    def give(kind, b, v):
        if kind == "output":
            assert b not in outputs
            outputs[b] = v
        else:
            bots[b].append(v)
            if len(bots[b]) == 2:
                ready.append(b)

    comparator = None
    for b, v in initial:
        give("bot", b, v)
    while ready:
        b = ready.popleft()
        assert len(bots[b]) == 2 and b in rules
        low, high = sorted(bots[b])
        bots[b] = []
        if (low, high) == target:
            comparator = b
        for (kind, dest), v in zip(rules[b], (low, high)):
            give(kind, dest, v)
    return comparator, outputs


sample = "value 5 goes to bot 2\nbot 2 gives low to bot 1 and high to bot 0\nvalue 3 goes to bot 1\nbot 1 gives low to output 1 and high to bot 0\nbot 0 gives low to output 2 and high to output 0\nvalue 2 goes to bot 2"
comparison, outputs = solve(sample, (2, 5))
assert comparison == 2 and outputs[0] * outputs[1] * outputs[2] == 30
comparison, outputs = solve(Path("../input.txt").read_text())
if Path.cwd().name == "02":
    answer = outputs[0] * outputs[1] * outputs[2]
else:
    assert comparison is not None, "No matching comparison"
    answer = comparison
print("Python:", answer)
