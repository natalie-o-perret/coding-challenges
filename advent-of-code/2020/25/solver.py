MODULUS = 20201227


def solve(source, part=1):
    words = source.split()
    if len(words) != 2 or any(not w.isascii() or not w.isdigit() for w in words):
        raise ValueError("Expected two public keys")
    card, door = map(int, words)
    if not 0 < card < MODULUS or not 0 < door < MODULUS:
        raise ValueError("Public key out of range")
    value = 1
    for loop in range(MODULUS):
        if value == card:
            return pow(door, loop, MODULUS)
        value = value * 7 % MODULUS
    raise ValueError("Public key is outside the subject subgroup")


def check():
    assert solve("5764801\n17807724") == 14897079
    assert solve("1\n7") == 1
    assert solve("7\n49") == 49
