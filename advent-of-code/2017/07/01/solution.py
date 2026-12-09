def solve(source, part):
    import re

    nodes, parents = {}, {}
    for line in source.splitlines():
        match = re.fullmatch(r"([a-z]+) \((\d+)\)(?: -> ([a-z]+(?:, [a-z]+)*))?", line)
        assert match
        name, weight, children = match.groups()
        assert name not in nodes
        nodes[name] = (int(weight), children.split(", ") if children else [])
    for name, (_, children) in nodes.items():
        for child in children:
            assert child in nodes and child not in parents
            parents[child] = name
    roots = set(nodes) - set(parents)
    assert len(roots) == 1
    root = roots.pop()
    totals, visiting = {}, set()

    def total(name):
        assert name not in visiting
        visiting.add(name)
        weight, children = nodes[name]
        totals[name] = weight + sum(total(c) for c in children)
        visiting.remove(name)
        return totals[name]

    total(root)
    assert len(totals) == len(nodes)
    if part == 1:
        return root

    def balanced(name, changed, delta):
        weight, children = nodes[name]
        sub = [balanced(c, changed, delta) for c in children]
        if any(x is None for x in sub) or len(set(sub)) > 1:
            return None
        return weight + (delta if name == changed else 0) + sum(sub)

    answers = []
    for name, (weight, _) in nodes.items():
        branch = name
        while branch in parents:
            parent = parents[branch]
            siblings = [c for c in nodes[parent][1] if c != branch]
            if siblings:
                delta = totals[siblings[0]] - totals[branch]
                if delta and balanced(root, name, delta) is not None:
                    answers.append(weight + delta)
                break
            branch = parent
    assert len(answers) == 1, "ambiguous or already balanced tower"
    return answers[0]


assert (
    solve(
        "root (1) -> left, right\nleft (1) -> a, b, c\na (2)\nb (2)\nc (3)\nright (7)",
        1,
    )
    == "root"
)
assert (
    solve(
        "pbga (66)\nxhth (57)\nebii (61)\nhavc (66)\nktlj (57)\nfwft (72) -> ktlj, cntj, xhth\nqoyq (66)\npadx (45) -> pbga, havc, qoyq\ntknk (41) -> ugml, padx, fwft\njptl (61)\nugml (68) -> gyxo, ebii, jptl\ngyxo (61)\ncntj (57)",
        1,
    )
    == "tknk"
)
with open("../input.txt") as source:
    print(f"Python: {solve(source.read(), 1)}")
