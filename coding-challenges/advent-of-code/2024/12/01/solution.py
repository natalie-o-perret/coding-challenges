from pathlib import Path


def solve(source, sides=False):
    rows = source.splitlines()
    if not rows or not rows[0] or any(len(row) != len(rows[0]) for row in rows):
        raise ValueError("Invalid garden")
    grid = {(x, y): c for y, row in enumerate(rows) for x, c in enumerate(row)}
    unseen, total = set(grid), 0
    while unseen:
        seed = unseen.pop()
        region, todo = {seed}, [seed]
        while todo:
            x, y = todo.pop()
            for dx, dy in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
                q = x + dx, y + dy
                if q in unseen and grid[q] == grid[seed]:
                    unseen.remove(q)
                    region.add(q)
                    todo.append(q)
        edges = corners = 0
        for x, y in region:
            edges += sum((x + dx, y + dy) not in region for dx, dy in [(1, 0), (-1, 0), (0, 1), (0, -1)])
            for dx in [-1, 1]:
                for dy in [-1, 1]:
                    a, b = (x + dx, y) in region, (x, y + dy) in region
                    corners += (not a and not b) or (a and b and (x + dx, y + dy) not in region)
        total += len(region) * (corners if sides else edges)
    return total


assert solve("AAAA\nBBCD\nBBCC\nEEEC") == 140
assert solve("AAAA\nBBCD\nBBCC\nEEEC", True) == 80
assert solve("AAA\nABA\nAAA", True) == 68
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text())}")
