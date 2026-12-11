from collections import defaultdict, deque


def solve(source, part):
    caves = defaultdict(set)
    for line in source.splitlines():
        if not line.strip():
            continue
        left, right = line.strip().split("-")
        if any(
            not name.isascii()
            or not name.isalpha()
            or not (name.islower() or name.isupper())
            for name in (left, right)
        ):
            raise ValueError("invalid cave name")
        caves[left].add(right)
        caves[right].add(left)
    if "start" not in caves or "end" not in caves:
        raise ValueError("missing start or end")
    bits = {
        name: 1 << i for i, name in enumerate(name for name in caves if name.islower())
    }
    start = ("start", bits["start"], part == 1)
    queue, seen = [start], {start}
    edges, reverse = {}, defaultdict(list)
    for state in queue:
        cave, mask, used = state
        following = []
        if cave != "end":
            for neighbour in caves[cave]:
                if neighbour == "start":
                    continue
                bit = bits.get(neighbour, 0)
                if bit & mask and used:
                    continue
                next_state = (neighbour, mask | bit, used or bool(bit & mask))
                following.append(next_state)
                reverse[next_state].append(state)
                if next_state not in seen:
                    seen.add(next_state)
                    queue.append(next_state)
        edges[state] = following
    relevant = {state for state in seen if state[0] == "end"}
    pending = list(relevant)
    for state in pending:
        for previous in reverse[state]:
            if previous not in relevant:
                relevant.add(previous)
                pending.append(previous)
    if start not in relevant:
        return 0
    indegree = {
        state: sum(previous in relevant for previous in reverse[state])
        for state in relevant
    }
    ready = deque(state for state in relevant if indegree[state] == 0)
    counts = defaultdict(int, {start: 1})
    processed = 0
    while ready:
        state = ready.popleft()
        processed += 1
        for following in edges[state]:
            if following in relevant:
                counts[following] += counts[state]
                indegree[following] -= 1
                if indegree[following] == 0:
                    ready.append(following)
    if processed != len(relevant):
        raise ValueError("infinitely many paths through big-cave cycles")
    return sum(counts[state] for state in relevant if state[0] == "end")
