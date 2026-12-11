from heapq import heappop, heappush
from pathlib import Path


def solve(source, tiles=False):
    rows = source.splitlines()
    if not rows or not rows[0] or any(len(row) != len(rows[0]) or any(c not in "#.SE" for c in row) for row in rows):
        raise ValueError("Invalid maze")
    cells = {(x, y): c for y, row in enumerate(rows) for x, c in enumerate(row) if c != "#"}
    starts = [p for p in cells if cells[p] == "S"]
    ends = [p for p in cells if cells[p] == "E"]
    if len(starts) != 1 or len(ends) != 1:
        raise ValueError("Expected one start and end")
    directions = [(1, 0), (0, 1), (-1, 0), (0, -1)]

    def distances(seeds, reverse=False):
        dist = {(*p, d): 0 for p, d in seeds}
        heap = [(0, state) for state in dist]
        while heap:
            score, state = heappop(heap)
            if score != dist[state]:
                continue
            x, y, d = state
            dx, dy = directions[d]
            sign = -1 if reverse else 1
            for next_state, cost in [((x, y, (d + 1) % 4), 1000), ((x, y, (d - 1) % 4), 1000), ((x + sign * dx, y + sign * dy, d), 1)]:
                if next_state[:2] in cells and score + cost < dist.get(next_state, float("inf")):
                    dist[next_state] = score + cost
                    heappush(heap, (score + cost, next_state))
        return dist

    forward = distances([(starts[0], 0)])
    reachable = [forward[(*ends[0], d)] for d in range(4) if (*ends[0], d) in forward]
    if not reachable:
        raise ValueError("No route")
    best = min(reachable)
    if not tiles:
        return best
    backward = distances([(ends[0], d) for d in range(4)], True)
    return len({state[:2] for state, score in forward.items() if score + backward.get(state, float("inf")) == best})


assert solve("#####\n#S.E#\n#####") == 2
assert solve("#####\n#S.E#\n#####", True) == 3
assert solve("#####\n#E.S#\n#####") == 2002
assert solve("#######\n#.....#\n#S#.#E#\n#.....#\n#######", True) == 12
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text())}")
