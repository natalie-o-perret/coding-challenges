def solve(text, part):
    total = 0
    for token in text.split():
        mass = int(token)
        if mass < 0:
            raise ValueError("negative mass")
        fuel = mass // 3 - 2
        total += fuel if part == 1 else max(0, fuel)
        while part == 2 and fuel > 0:
            fuel = max(0, fuel // 3 - 2)
            total += fuel
    return total


def check():
    assert solve("12 14 1969 100756", 1) == 34241
    assert solve("12 14 1969 100756", 2) == 51316
    assert solve("0 2", 2) == 0
    assert solve("2", 1) == -2
    return True
