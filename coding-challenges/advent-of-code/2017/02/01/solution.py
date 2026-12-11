def solve(source, part):
    answer = 0
    for line in source.splitlines():
        row = list(map(int, line.split()))
        assert row and all(n > 0 for n in row)
        if part == 1:
            answer += max(row) - min(row)
        else:
            pairs = [
                max(a, b) // min(a, b)
                for i, a in enumerate(row)
                for b in row[i + 1 :]
                if max(a, b) % min(a, b) == 0
            ]
            assert len(pairs) == 1
            answer += pairs[0]
    return answer


assert solve("2 4\n3 9", 1) == 8
assert solve("5 9 2 8\n9 4 7 3\n3 8 6 5", 1) == 18
with open("../input.txt") as source:
    print(f"Python: {solve(source.read(), 1)}")
