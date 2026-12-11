def solve(source, part):
    total = 0
    for line in source.splitlines():
        words = line.split()
        if part == 2:
            words = ["".join(sorted(word)) for word in words]
        total += len(words) == len(set(words))
    return total


assert solve("abc bca\nfoo bar\nx x\nabc cab bca", 1) == 3
assert solve("aa bb cc dd ee\naa bb cc dd aa\naa bb cc dd aaa\nabc bca", 1) == 3
with open("../input.txt") as source:
    print(f"Python: {solve(source.read(), 1)}")
