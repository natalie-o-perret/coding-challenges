def solve(source, part):
    graph = {}
    for line in source.strip().splitlines():
        left, right = line.split(" <-> ")
        node = int(left)
        graph.setdefault(node, set())
        for neighbour in map(int, right.split(", ")):
            assert node >= 0 and neighbour >= 0
            graph[node].add(neighbour)
            graph.setdefault(neighbour, set()).add(node)
    assert 0 in graph
    unseen = set(graph)
    groups = zero = 0
    while unseen:
        root = next(iter(unseen))
        seen, pending = set(), [root]
        while pending:
            node = pending.pop()
            if node not in seen:
                seen.add(node)
                pending.extend(graph[node] - seen)
        if 0 in seen:
            zero = len(seen)
        unseen -= seen
        groups += 1
    return zero if part == 1 else groups
