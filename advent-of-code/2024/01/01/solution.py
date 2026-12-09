def solve(source, part2):
    rows = [list(map(int, line.split())) for line in source.splitlines() if line.strip()]
    assert all(len(row) == 2 for row in rows), 'expected two columns'
    left = sorted(row[0] for row in rows)
    right = sorted(row[1] for row in rows)
    if part2:
        from collections import Counter
        counts = Counter(right)
        return sum(n * counts[n] for n in left)
    return sum(abs(a-b) for a,b in zip(left,right))

if __name__ == "__main__":
    assert solve('1 3\n2 2\n3 3\n', False) == 2
    assert solve('1 3\n2 2\n3 3\n', True) == 8
    from pathlib import Path
    print("Python:", solve(Path("../input.txt").read_text(), False))
