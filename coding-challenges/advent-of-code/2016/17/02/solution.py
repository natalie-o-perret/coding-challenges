from collections import deque
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "common"))
from md5 import hex_md5


def solve(passcode, longest=False):
    if not passcode or not passcode.isascii() or any(c.isspace() for c in passcode):
        raise ValueError("Invalid passcode")
    queue = deque([(0, 0, "")])
    best = None
    while queue:
        x, y, path = queue.popleft()
        if (x, y) == (3, 3):
            if not longest:
                return path
            best = len(path)
            continue
        moves = [(0, -1, "U"), (0, 1, "D"), (-1, 0, "L"), (1, 0, "R")]
        for door, (dx, dy, letter) in zip(hex_md5(passcode + path), moves):
            xx, yy = x + dx, y + dy
            if door in "bcdef" and 0 <= xx < 4 and 0 <= yy < 4:
                queue.append((xx, yy, path + letter))
    if best is None:
        raise ValueError("No route to vault")
    return best


assert solve("ihgpwlah") == "DDRRRD"
assert solve("ihgpwlah", True) == 370
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text().strip(), True)}")
