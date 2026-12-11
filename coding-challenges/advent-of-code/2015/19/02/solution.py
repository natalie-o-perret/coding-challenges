import heapq
import re
from collections import defaultdict, deque
from math import inf
from pathlib import Path


def atoms(text):
    tokens = tuple(re.findall(r"[A-Z][a-z]?|e", text))
    if not tokens or "".join(tokens) != text:
        raise ValueError("Invalid molecule")
    return tokens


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


def reverse_search(rules, target):
    if any(len(right) < len(left) for left, right in rules):
        raise ValueError("Raw-string search requires nonshrinking rules")
    shrink = max(1, max(len(right) - len(left) for left, right in rules))

    def heuristic(molecule):
        return (len(molecule) - 1 + shrink - 1) // shrink

    queue = [(heuristic(target), 0, target)]
    best = {target: 0}
    while queue:
        _, cost, molecule = heapq.heappop(queue)
        if cost != best[molecule]:
            continue
        if molecule == "e":
            return cost
        for left, right in rules:
            for i in range(len(molecule) - len(right) + 1):
                if molecule[i : i + len(right)] == right:
                    next_molecule = molecule[:i] + left + molecule[i + len(right) :]
                    if cost + 1 < best.get(next_molecule, inf):
                        best[next_molecule] = cost + 1
                        heapq.heappush(
                            queue,
                            (
                                cost + 1 + heuristic(next_molecule),
                                cost + 1,
                                next_molecule,
                            ),
                        )
    raise ValueError("Molecule cannot be derived from e")


def chart_minimum(rules, target):
    symbols = {"e", *target}
    for left, right in rules:
        symbols.update(left + right)
    ids = {symbol: i for i, symbol in enumerate(sorted(symbols))}
    size = len(ids)
    units = []
    binary = defaultdict(list)
    for left, right in rules:
        parent = ids[left[0]]
        children = [ids[token] for token in right]
        if len(children) == 1:
            units.append((parent, children[0]))
        else:
            for i in range(len(children) - 2):
                binary[children[i]].append((parent, size, int(i == 0)))
                parent = size
                size += 1
            binary[children[-2]].append((parent, children[-1], int(len(children) == 2)))
    # Unit closure includes cycles. Only the first binarised edge costs a rewrite.
    closure = [[inf] * size for _ in range(size)]
    for i in range(size):
        closure[i][i] = 0
    for parent, child in units:
        closure[child][parent] = min(closure[child][parent], 1)
    for k in range(size):
        for i in range(size):
            if closure[i][k] < inf:
                for j in range(size):
                    closure[i][j] = min(closure[i][j], closure[i][k] + closure[k][j])
    ancestors = [[(j, c) for j, c in enumerate(row) if c < inf] for row in closure]
    n = len(target)
    chart = [[{} for _ in range(n + 1)] for _ in range(n)]
    for length in range(1, n + 1):
        for start in range(n - length + 1):
            end = start + length
            cell = {ids[target[start]]: 0} if length == 1 else {}
            for split in range(start + 1, end):
                right = chart[split][end]
                for child, cost in chart[start][split].items():
                    for parent, sibling, weight in binary[child]:
                        if sibling in right:
                            value = cost + right[sibling] + weight
                            cell[parent] = min(cell.get(parent, inf), value)
            for child, cost in list(cell.items()):
                for parent, weight in ancestors[child]:
                    cell[parent] = min(cell.get(parent, inf), cost + weight)
            chart[start][end] = cell
    if ids["e"] not in chart[0][n]:
        raise ValueError("Molecule cannot be derived from e")
    return chart[0][n][ids["e"]]


def minimum(rules, target):
    try:
        token_rules = [(atoms(left), atoms(right)) for left, right in rules]
        token_target = atoms(target)
    except ValueError:
        return reverse_search(rules, target)
    all_atoms = set(token_target)
    for _, right in token_rules:
        all_atoms.update(right)
    # Raw matches must not land inside atoms or across an X + e boundary.
    safe = all(len(left) == 1 for left, _ in token_rules) and all(
        left not in atom or left == atom for left, _ in rules for atom in all_atoms
    )
    safe = safe and not any(
        len(left) == 2
        and left.endswith("e")
        and left[0] in all_atoms
        and "e" in all_atoms
        for left, _ in rules
    )
    if not safe:
        return reverse_search(rules, target)
    return chart_minimum(token_rules, token_target)


def check():
    sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n"
    assert minimum(*parse(sample + "HOH")) == 3
    assert minimum(*parse(sample + "HOHOHO")) == 6
    assert minimum(*parse("e => AB\nAB => ABA\n\nABA")) == 2
    assert minimum(*parse("e => ABCD\n\nABCD")) == 1
    assert minimum(*parse("e => He\nH => HO\n\nHOe")) == 2
    assert minimum(*parse("e => H2O\nH => OO\n\nOO2O")) == 2
    assert minimum(*parse("e => BH\nB => H\nH => e\nHe => ZZ\n\nZZ")) == 4
    # Every subset, including unit cycles and unreachable words, checked against BFS.
    choices = [
        (atoms(a), atoms(b))
        for a, b in [
            ("e", "A"),
            ("e", "B"),
            ("A", "AA"),
            ("A", "B"),
            ("B", "AB"),
            ("B", "A"),
        ]
    ]
    for mask in range(64):
        rules = [r for i, r in enumerate(choices) if mask & (1 << i)]
        distances = {("e",): 0}
        queue = deque(distances)
        while queue:
            word = queue.popleft()
            for left, right in rules:
                for i, token in enumerate(word):
                    if token == left[0]:
                        new = word[:i] + right + word[i + 1 :]
                        if len(new) <= 3 and new not in distances:
                            distances[new] = distances[word] + 1
                            queue.append(new)
        for length in range(1, 4):
            for bits in range(1 << length):
                word = tuple("AB"[(bits >> i) & 1] for i in range(length))
                try:
                    result = chart_minimum(rules, word)
                except ValueError:
                    result = None
                assert result == distances.get(word), (rules, word, result, distances)


check()
print(f"Python: {minimum(*parse(Path('../input.txt').read_text()))}")
