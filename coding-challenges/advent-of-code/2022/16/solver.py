import re
from collections import deque
from functools import cache


def solve(source, part):
    graph, rates = {}, {}
    for line in source.splitlines():
        match = re.fullmatch(
            r"Valve ([A-Z]+) has flow rate=(\d+); tunnels? leads? to valves? (.+)", line
        )
        assert match
        name, rate, neighbours = match.groups()
        graph[name], rates[name] = neighbours.split(", "), int(rate)
    valves = [v for v in graph if rates[v]]
    distances = {}
    for start in set(valves + ["AA"]):
        queue, seen = deque([(start, 0)]), {start}
        while queue:
            node, d = queue.popleft()
            distances[start, node] = d
            for other in graph[node]:
                if other not in seen:
                    seen.add(other)
                    queue.append((other, d + 1))

    @cache
    def best(node, time, mask):
        result = 0
        for i, valve in enumerate(valves):
            left = time - distances.get((node, valve), time) - 1
            if mask & (1 << i) and left > 0:
                result = max(
                    result, rates[valve] * left + best(valve, left, mask ^ (1 << i))
                )
        return result

    mask = (1 << len(valves)) - 1
    if part == 1:
        return best("AA", 30, mask)
    return max(
        best("AA", 26, subset) + best("AA", 26, mask ^ subset)
        for subset in range(mask + 1)
    )
