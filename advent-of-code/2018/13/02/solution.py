from pathlib import Path


def solve(source, last=True):
    tracks = {}
    carts = []
    for y, line in enumerate(source.splitlines()):
        for x, ch in enumerate(line):
            if ch in "^>v<":
                carts.append([x, y, "^>v<".index(ch), 0, True])
                ch = "|" if ch in "^v" else "-"
            if ch not in " -|/\\+":
                raise ValueError("Invalid track")
            if ch != " ":
                tracks[x, y] = ch
    if not carts:
        raise ValueError("No carts")
    seen = set()
    while True:
        live = sorted((c for c in carts if c[4]), key=lambda c: (c[1], c[0]))
        if last and len(live) == 1:
            return f"{live[0][0]},{live[0][1]}"
        if not live:
            raise ValueError("No surviving cart")
        state = tuple(tuple(c[:4]) for c in live)
        if state in seen:
            raise ValueError("No terminating collision")
        seen.add(state)
        occupied = {(c[0], c[1]): c for c in live}
        for c in live:
            if not c[4]:
                continue
            del occupied[c[0], c[1]]
            dx, dy = ((0, -1), (1, 0), (0, 1), (-1, 0))[c[2]]
            c[0] += dx
            c[1] += dy
            pos = c[0], c[1]
            if pos not in tracks:
                raise ValueError("Cart left the track")
            if pos in occupied:
                other = occupied.pop(pos)
                c[4] = other[4] = False
                if not last:
                    return f"{pos[0]},{pos[1]}"
                continue
            track = tracks[pos]
            if track == "/":
                c[2] ^= 1
            elif track == "\\":
                c[2] = 3 - c[2]
            elif track == "+":
                c[2] = (c[2] + c[3] - 1) % 4
                c[3] = (c[3] + 1) % 3
            occupied[pos] = c


SAMPLE = "/>-<\\\n|   |\n| /<+-\\\n| | | v\n\\>+</ |\n  |   ^\n  \\<->/"
assert solve(SAMPLE, False) == "2,0"
assert solve(SAMPLE) == "6,4"
assert solve("><", False) == "1,0"
assert solve(">><") == "1,0"
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text())}")
