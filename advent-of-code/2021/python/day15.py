from heapq import heappop, heappush


def solve(source, part):
    rows = source.split()
    if not rows or any(
        len(row) != len(rows[0]) or set(row) - set("123456789") for row in rows
    ):
        raise ValueError("invalid risk grid")
    original_width, original_height = len(rows[0]), len(rows)
    factor = 1 if part == 1 else 5
    width, height = original_width * factor, original_height * factor
    distances, queue = {(0, 0): 0}, [(0, 0, 0)]
    while queue:
        distance, x, y = heappop(queue)
        if distance != distances[x, y]:
            continue
        if (x, y) == (width - 1, height - 1):
            return distance
        for a, b in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if 0 <= a < width and 0 <= b < height:
                risk = (
                    int(rows[b % original_height][a % original_width])
                    + a // original_width
                    + b // original_height
                    - 1
                ) % 9 + 1
                candidate = distance + risk
                if candidate < distances.get((a, b), float("inf")):
                    distances[a, b] = candidate
                    heappush(queue, (candidate, a, b))
    raise ValueError("unreachable exit")
