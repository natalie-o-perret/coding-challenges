import re


def solve(source):
    claims = []
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(r"\s*#(\d+) @ (\d+),(\d+): (\d+)x(\d+)\s*", line)
        if match is None:
            raise ValueError("invalid claim")
        identifier, x, y, width, height = map(int, match.groups())
        if not width or not height or any(c[0] == identifier for c in claims):
            raise ValueError("empty or duplicate claim")
        claims.append((identifier, x, y, x + width, y + height))
    overlapping = set()
    for i, (identifier, x, y, right, bottom) in enumerate(claims):
        for other, ox, oy, OR, OB in claims[:i]:
            if x < OR and ox < right and y < OB and oy < bottom:
                overlapping.update((identifier, other))
    intact = [identifier for identifier, *_ in claims if identifier not in overlapping]
    if len(intact) != 1:
        raise ValueError("expected exactly one intact claim")
    return intact[0]


if __name__ == "__main__":
    assert solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2") == 3
    assert solve("#42 @ 999999999,0: 2x2") == 42
    print(f"Python: {solve(open('../input.txt').read())}")
