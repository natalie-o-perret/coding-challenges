from collections import defaultdict, deque


def solve(source, threshold=1000):
    text = source.strip()
    if not text.startswith('^') or not text.endswith('$'):
        raise ValueError('Missing anchors')
    graph = defaultdict(set)
    current = {(0, 0)}
    stack = []
    for c in text[1:-1]:
        if c in 'NESW':
            dx, dy = {'N': (0, -1), 'S': (0, 1), 'E': (1, 0), 'W': (-1, 0)}[c]
            following = set()
            for x, y in current:
                q = x + dx, y + dy
                graph[x, y].add(q)
                graph[q].add((x, y))
                following.add(q)
            current = following
        elif c == '(':
            stack.append((current.copy(), set()))
        elif c == '|' and stack:
            start, ends = stack[-1]
            ends.update(current)
            current = start.copy()
        elif c == ')' and stack:
            _, ends = stack.pop()
            current |= ends
        else:
            raise ValueError('Invalid expression')
    if stack:
        raise ValueError('Unclosed group')
    distance = {(0, 0): 0}
    queue = deque(distance)
    while queue:
        p = queue.popleft()
        for q in graph[p]:
            if q not in distance:
                distance[q] = distance[p] + 1
                queue.append(q)
    return max(distance.values()), sum(d >= threshold for d in distance.values())


def check():
    assert solve('^(E|NNNN)SSSS$') == (5, 0)
    assert solve('^' + 'E' * 1001 + '$') == (1001, 2)
    assert solve('^WNE$')[0] == 3
    assert solve('^ENWWW(NEEE|SSE(EE|N))$')[0] == 10
    assert solve('^N(E|W)N$', 2) == (3, 4)
    assert solve('^N(E|)N$')[0] == 3
