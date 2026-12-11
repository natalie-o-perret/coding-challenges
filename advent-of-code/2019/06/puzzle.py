def parents(text):
    result = {}
    for line in text.split():
        a, b = line.split(")")
        if not a or not b or b in result:
            raise ValueError("invalid orbit")
        result[b] = a
    return result


def ancestors(tree, node):
    path = []
    seen = {node}
    while node in tree:
        node = tree[node]
        if node in seen:
            raise ValueError("orbit cycle")
        seen.add(node)
        path.append(node)
    return path


def solve(text, part):
    tree = parents(text)
    if part == 1:
        return sum(len(ancestors(tree, node)) for node in tree)
    if "YOU" not in tree or "SAN" not in tree:
        raise ValueError("missing transfer endpoints")
    a, b = ancestors(tree, "YOU"), ancestors(tree, "SAN")
    indices = {node: i for i, node in enumerate(a)}
    return min(i + indices[node] for i, node in enumerate(b) if node in indices)


def check():
    sample = "COM)B B)C C)D D)E E)F B)G G)H D)I E)J J)K K)L"
    assert solve(sample, 1) == 42
    assert solve(sample + " K)YOU I)SAN", 2) == 4
    return True
