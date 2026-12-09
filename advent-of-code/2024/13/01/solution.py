from pathlib import Path
import re


def extended_gcd(a, b):
    if b == 0:
        return a, 1, 0
    g, x, y = extended_gcd(b, a % b)
    return g, y, x - a // b * y


def cost(ax, ay, bx, by, px, py, limit=None):
    det = ax * by - ay * bx
    if det:
        a, ra = divmod(px * by - py * bx, det)
        b, rb = divmod(ax * py - ay * px, det)
        return 3 * a + b if ra == rb == 0 and min(a, b) >= 0 and (limit is None or max(a, b) <= limit) else 0
    if ax * py != ay * px or bx * py != by * px:
        return 0
    u, v, target = (ax, bx, px) if ax or bx else (ay, by, py)
    if u == v == 0:
        return 0
    if u == 0:
        b, remainder = divmod(target, v)
        return b if not remainder and (limit is None or b <= limit) else 0
    if v == 0:
        a, remainder = divmod(target, u)
        return 3 * a if not remainder and (limit is None or a <= limit) else 0
    g, x, y = extended_gcd(u, v)
    if target % g:
        return 0
    a, b, da, db = x * (target // g), y * (target // g), v // g, u // g
    lo, hi = -(a // da), b // db
    if limit is not None:
        lo = max(lo, -((limit - b) // db))
        hi = min(hi, (limit - a) // da)
    if lo > hi:
        return 0
    k = lo if 3 * da >= db else hi
    return 3 * (a + k * da) + b - k * db


def solve(source, shifted=False):
    total = 0
    for block in source.replace("\r\n", "\n").strip().split("\n\n"):
        match = re.fullmatch(r"Button A: X\+(\d+), Y\+(\d+)\s+Button B: X\+(\d+), Y\+(\d+)\s+Prize: X=(\d+), Y=(\d+)", block.strip())
        if not match:
            raise ValueError("Invalid claw machine")
        ax, ay, bx, by, px, py = map(int, match.groups())
        offset = 10**13 if shifted else 0
        total += cost(ax, ay, bx, by, px + offset, py + offset, None if shifted else 100)
    return total


assert cost(94, 34, 22, 67, 8400, 5400, 100) == 280
assert cost(2, 2, 1, 1, 4, 4) == 4
assert cost(1, 1, 4, 4, 8, 8) == 2
assert cost(0, 2, 0, 3, 0, 7) == 7
assert cost(2, 2, 4, 4, 3, 3) == 0
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text())}")
