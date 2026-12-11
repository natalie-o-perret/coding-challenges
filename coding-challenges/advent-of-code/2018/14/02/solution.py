def recipes_before(text):
    if not text or not text.isascii() or not text.isdigit():
        raise ValueError("Expected decimal digits")
    target = bytes(map(int, text))
    scores = bytearray([3, 7])
    initial = scores.find(target)
    if initial >= 0:
        return initial
    a, b = 0, 1
    while True:
        total = scores[a] + scores[b]
        for digit in [1, total % 10] if total >= 10 else [total]:
            scores.append(digit)
            if scores.endswith(target):
                return len(scores) - len(target)
        a = (a + scores[a] + 1) % len(scores)
        b = (b + scores[b] + 1) % len(scores)


def solve(source):
    return recipes_before(source.strip())


if __name__ == "__main__":
    assert solve("3") == 0
    assert solve("7") == 1
    assert solve("37") == 0
    assert solve("1") == 2
    assert solve("10") == 2
    assert solve("51589") == 9
    assert solve("01245") == 5
    assert solve("59414") == 2018
    with open("../input.txt") as source:
        print(f"Python: {solve(source.read())}")
