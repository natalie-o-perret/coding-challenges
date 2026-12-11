def solve(text, part):
    graph = {}
    for line in text.splitlines():
        a, b = line.split("-")
        assert a and b and a != b
        graph.setdefault(a, set()).add(b)
        graph.setdefault(b, set()).add(a)
    nodes = sorted(graph)
    if part == 1:
        return str(
            sum(
                c in graph[a]
                and c in graph[b]
                and any(x.startswith("t") for x in (a, b, c))
                for i, a in enumerate(nodes)
                for j, b in enumerate(nodes[i + 1 :], i + 1)
                if b in graph[a]
                for c in nodes[j + 1 :]
            )
        )
    best = []

    def search(clique, candidates):
        nonlocal best
        if len(clique) > len(best) or len(clique) == len(best) and clique < best:
            best = clique
        for i, v in enumerate(candidates):
            if len(clique) + len(candidates) - i < len(best):
                break
            search(clique + [v], [w for w in candidates[i + 1 :] if w in graph[v]])

    search([], nodes)
    return ",".join(best)
