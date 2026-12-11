import heapq
import re


def solve(source, risk_only=False):
    match = re.fullmatch(r'depth: (\d+)\s+target: (\d+),(\d+)\s*', source.strip())
    if not match:
        raise ValueError('Invalid cave')
    depth, tx, ty = map(int, match.groups())
    erosion = {}

    def region(x, y):
        pending = [(x, y)]
        while pending:
            a, b = pending[-1]
            if (a, b) in erosion:
                pending.pop()
                continue
            if (a, b) in ((0, 0), (tx, ty)):
                geo = 0
            elif b == 0:
                geo = a * 16807
            elif a == 0:
                geo = b * 48271
            elif (a - 1, b) not in erosion:
                pending.append((a - 1, b))
                continue
            elif (a, b - 1) not in erosion:
                pending.append((a, b - 1))
                continue
            else:
                geo = erosion[a - 1, b] * erosion[a, b - 1]
            erosion[a, b] = (geo + depth) % 20183
        return erosion[x, y] % 3

    risk = sum(region(x, y) for y in range(ty + 1) for x in range(tx + 1))
    if risk_only:
        return risk, 0
    if region(0, 0) == 1:
        raise ValueError('Torch forbidden at endpoint')
    distances = {(0, 0, 1): 0}
    queue = [(0, 0, 0, 1)]
    while queue:
        time, x, y, tool = heapq.heappop(queue)
        if time != distances[x, y, tool]:
            continue
        if (x, y, tool) == (tx, ty, 1):
            return risk, time
        neighbours = [(x, y, 3 - region(x, y) - tool, 7)]
        neighbours += [(nx, ny, tool, 1) for nx, ny in ((x-1, y), (x+1, y), (x, y-1), (x, y+1)) if nx >= 0 and ny >= 0 and region(nx, ny) != tool]
        for nx, ny, nt, cost in neighbours:
            value = time + cost
            if value < distances.get((nx, ny, nt), float('inf')):
                distances[nx, ny, nt] = value
                heapq.heappush(queue, (value, nx, ny, nt))


def check():
    assert solve('depth: 1\ntarget: 0,0', risk_only=True)[0] == 1
    assert solve('depth: 27\ntarget: 2,5') == (11, 9)
    assert solve('depth: 510\ntarget: 10,10') == (114, 45)
    assert solve('depth: 0\ntarget: 0,0') == (0, 0)
    assert solve('depth: 2\ntarget: 1,1') == (6, 2)
