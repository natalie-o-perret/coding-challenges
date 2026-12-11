from pathlib import Path


def solve(n):
    if n < 1:
        raise ValueError("Expected positive elf count")
    p = 1 << (n.bit_length() - 1)
    q = 1
    while q * 3 <= n:
        q *= 3
    return 2 * (n - p) + 1, n if n == q else n - q if n <= 2 * q else 2 * n - 3 * q


assert solve(5) == (3, 2)
assert solve(1) == (1, 1)
assert solve(9) == (3, 9)
if __name__ == "__main__":
    print(f"Python: {solve(int(Path('../input.txt').read_text()))[0]}")
