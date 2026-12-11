def solve(source, part2):
    rules, updates = source.replace('\r','').strip().split('\n\n')
    edges = [tuple(map(int,line.split('|'))) for line in rules.splitlines()]
    assert all(len(e) == 2 for e in edges)
    total = 0
    for line in updates.splitlines():
        row = list(map(int,line.split(',')))
        assert len(row) % 2 == 1 and len(set(row)) == len(row), 'invalid update'
        valid = all(a not in row or b not in row or row.index(a) < row.index(b) for a,b in edges)
        if valid and not part2: total += row[len(row)//2]
        if not valid and part2:
            pending, ordered = row[:], []
            while pending:
                ready = next((v for v in pending if not any(b == v and a in pending for a,b in edges)), None)
                assert ready is not None, 'cyclic induced rules'
                ordered.append(ready)
                pending.remove(ready)
            total += ordered[len(row)//2]
    return total

if __name__ == "__main__":
    assert solve('1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n', False) == 2
    assert solve('1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n', True) == 4
    from pathlib import Path
    print("Python:", solve(Path("../input.txt").read_text(), False))
