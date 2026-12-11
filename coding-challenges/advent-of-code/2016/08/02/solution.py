from pathlib import Path
import re


def display(source, width=50, height=6):
    pixels = [[False] * width for _ in range(height)]
    for line in source.strip().splitlines():
        if m := re.fullmatch(r"rect ([0-9]+)x([0-9]+)", line):
            a, b = map(int, m.groups())
            if not 0 <= a <= width or not 0 <= b <= height:
                raise ValueError("invalid rectangle")
            for y in range(b):
                pixels[y][:a] = [True] * a
        elif m := re.fullmatch(r"rotate (row y|column x)=([0-9]+) by ([0-9]+)", line):
            axis, a, b = m.groups()
            a, b = int(a), int(b)
            if axis == "row y":
                if a >= height:
                    raise ValueError("row out of bounds")
                old = pixels[a][:]
                for x in range(width):
                    pixels[a][(x + b) % width] = old[x]
            else:
                if a >= width:
                    raise ValueError("column out of bounds")
                old = [row[a] for row in pixels]
                for y in range(height):
                    pixels[(y + b) % height][a] = old[y]
        else:
            raise ValueError("invalid instruction")
    return pixels


def solve(source, part):
    pixels = display(source)
    return (
        str(sum(map(sum, pixels)))
        if part == 1
        else "\n".join("".join("#" if p else "." for p in row) for row in pixels)
    )


assert (
    solve(
        "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1",
        2,
    )
    == "....#.#...........................................\n#.#...............................................\n.#................................................\n.#................................................\n..................................................\n.................................................."
)
assert display(
    "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1",
    7,
    3,
) == [[c == "#" for c in row] for row in [".#..#.#", "#.#....", ".#....."]]
print("Python: " + solve(Path("../input.txt").read_text(), 2))
