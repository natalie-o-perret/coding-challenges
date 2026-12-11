from collections import Counter


def polymer(source, steps):
    lines = source.strip().splitlines()
    if not lines or not lines[0].strip():
        raise ValueError("missing polymer")
    template = lines[0].strip()
    if not template.isascii() or not template.isalpha() or template != template.upper():
        raise ValueError("invalid polymer template")
    rules = {}
    for line in lines[1:]:
        if not line.strip():
            continue
        pair, insertion = line.strip().split(" -> ")
        if (
            len(pair) != 2
            or len(insertion) != 1
            or pair in rules
            or any(
                character not in "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
                for character in pair + insertion
            )
        ):
            raise ValueError("invalid polymer rule")
        rules[pair] = insertion
    counts = Counter(template[i : i + 2] for i in range(len(template) - 1))
    for _ in range(steps):
        following = Counter()
        for pair, count in counts.items():
            if pair in rules:
                insertion = rules[pair]
                following[pair[0] + insertion] += count
                following[insertion + pair[1]] += count
            else:
                following[pair] += count
        counts = following
    letters = Counter({template[-1]: 1})
    for pair, count in counts.items():
        letters[pair[0]] += count
    return max(letters.values()) - min(letters.values())


def solve(source, part):
    return polymer(source, 10 if part == 1 else 40)
