from pathlib import Path


def solve(source, steps, stuck=False):
    rows = source.rstrip("\r\n").splitlines()
    if (
        steps < 0
        or not rows
        or not rows[0]
        or any(len(row) != len(rows[0]) or set(row) - {"#", "."} for row in rows)
    ):
        raise ValueError("Invalid grid or step count")
    width, height = len(rows[0]), len(rows)
    corners = {(0, 0), (width - 1, 0), (0, height - 1), (width - 1, height - 1)}
    lights = {
        (x, y)
        for y, row in enumerate(rows)
        for x, cell in enumerate(row)
        if cell == "#"
    }
    if stuck:
        lights |= corners
    for _ in range(steps):
        next_lights = set()
        for y in range(height):
            for x in range(width):
                neighbours = sum(
                    (x + dx, y + dy) in lights
                    for dy in (-1, 0, 1)
                    for dx in (-1, 0, 1)
                    if dx or dy
                )
                if neighbours == 3 or (neighbours == 2 and (x, y) in lights):
                    next_lights.add((x, y))
        lights = next_lights | corners if stuck else next_lights
    return len(lights)


sample = ".#.#.#\n...##.\n#....#\n..#...\n#.#..#\n####.."
assert solve(sample, 4) == 4
assert solve(sample, 5, True) == 17
assert solve("...\n...\n...", 100) == 0
assert solve("...\n...\n...", 100, True) == 4
assert solve("...\n...\n...", 0, True) == 4
assert solve("###\n...", 1) == 2
assert solve("###", 1) == 1
assert solve(".", 100, True) == 1
assert solve("...", 100, True) == 2
assert solve(".\n.\n.", 100, True) == 2
assert solve("#", 1) == 0
for invalid in ("", "..\n.", ".x", " ."):
    try:
        solve(invalid, 1)
    except ValueError:
        pass
    else:
        raise AssertionError("Invalid grid accepted")

if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text(), 100, True)}")
