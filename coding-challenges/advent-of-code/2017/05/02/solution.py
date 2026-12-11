def solve(source, part):
    jumps = [int(x) for x in source.split()]
    position = steps = 0
    while 0 <= position < len(jumps):
        offset = jumps[position]
        jumps[position] += -1 if part == 2 and offset >= 3 else 1
        position += offset
        steps += 1
    return steps


assert solve("-1", 2) == 1
assert solve("0\n3\n0\n1\n-3", 2) == 10
with open("../input.txt") as source:
    print(f"Python: {solve(source.read(), 2)}")
