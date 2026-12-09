def safe(row):
    delta = [b-a for a,b in zip(row,row[1:])]
    return all(1 <= d <= 3 for d in delta) or all(-3 <= d <= -1 for d in delta)

def solve(source, part2):
    rows = [list(map(int, line.split())) for line in source.splitlines() if line.strip()]
    return sum(safe(r) or (part2 and any(safe(r[:i]+r[i+1:]) for i in range(len(r)))) for r in rows)

if __name__ == "__main__":
    assert solve('1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n', False) == 2
    assert solve('1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n', True) == 5
    from pathlib import Path
    print("Python:", solve(Path("../input.txt").read_text(), False))
