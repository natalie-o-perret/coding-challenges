def recipes_after(count):
    if count < 0:
        raise ValueError("Recipe count must be nonnegative")
    scores = bytearray([3, 7])
    a, b = 0, 1
    while len(scores) < count + 10:
        total = scores[a] + scores[b]
        if total >= 10:
            scores.append(1)
        scores.append(total % 10)
        a = (a + scores[a] + 1) % len(scores)
        b = (b + scores[b] + 1) % len(scores)
    return "".join(str(digit) for digit in scores[count : count + 10])


def solve(source):
    text = source.strip()
    if not text or not text.isascii() or not text.isdigit():
        raise ValueError("Expected decimal digits")
    return recipes_after(int(text))


if __name__ == "__main__":
    assert recipes_after(0) == "3710101245"
    assert recipes_after(9) == "5158916779"
    assert recipes_after(5) == "0124515891"
    assert recipes_after(2018) == "5941429882"
    with open("../input.txt") as source:
        print(f"Python: {solve(source.read())}")
