from math import gcd


def affine(text, size):
    if size <= 1:
        raise ValueError('Invalid deck size')
    a, b = 1, 0
    for line in text.splitlines():
        if not line.strip():
            continue
        if line == 'deal into new stack':
            c, d = -1, -1
        elif line.startswith('cut '):
            c, d = 1, -int(line[4:])
        elif line.startswith('deal with increment '):
            c, d = int(line[20:]), 0
            if gcd(c, size) != 1:
                raise ValueError('Increment must permute the deck')
        else:
            raise ValueError('Unknown shuffle')
        a, b = c * a % size, (c * b + d) % size
    return a, b


def repeat(pair, count, size):
    if count < 0:
        raise ValueError('Negative repetition count')
    a, b = pair
    c, d = 1, 0
    while count:
        if count & 1:
            c, d = a * c % size, (a * d + b) % size
        a, b = a * a % size, (a * b + b) % size
        count //= 2
    return c, d


def shuffle(text, size, count, position, inverse=False):
    a, b = repeat(affine(text, size), count, size)
    return (position - b) * pow(a, -1, size) % size if inverse else (a * position + b) % size


def answer(text, part2):
    return shuffle(text, 119315717514047, 101741582076661, 2020, True) if part2 else shuffle(text, 10007, 1, 2019)


def checks():
    sample = 'deal with increment 7\ndeal into new stack\ndeal into new stack'
    assert [shuffle(sample, 10, 1, i, True) for i in range(10)] == [0, 3, 6, 9, 2, 5, 8, 1, 4, 7]
    assert shuffle('cut -3', 10, 7, 4) == 5
    assert shuffle('cut -3', 10, 7, 5, True) == 4
    n = 10**80 + 7
    assert shuffle('cut 123456789012345678901234567890', n, 11, 42, True) == (42 + 11 * 123456789012345678901234567890) % n
