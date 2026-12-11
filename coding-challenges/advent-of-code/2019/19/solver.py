import sys
sys.path.insert(0, '../..')
import intcode


def beam(program, x, y):
    result = intcode.execute(program, (x, y))
    if result not in ([0], [1]):
        raise ValueError('Beam must return one boolean')
    return bool(result[0])


def square(probe, size):
    # Diagonal DP checks every cell, without assuming convex or monotone beams.
    if size <= 0:
        raise ValueError('Invalid square size')
    previous, older, diagonal = [], [], 0
    while True:
        current = []
        for x in range(diagonal + 1):
            y = diagonal - x
            edge = 0
            if probe(x, y):
                edge = 1 + min(previous[x - 1] if x else 0,
                               previous[x] if y else 0,
                               older[x - 1] if x and y else 0)
            current.append(edge)
            if edge >= size:
                return (x - size + 1) * 10000 + y - size + 1
        older, previous, diagonal = previous, current, diagonal + 1


def answer(text, part2):
    program = intcode.parse(text)
    probe = lambda x, y: beam(program, x, y)
    return square(probe, 100) if part2 else sum(probe(x, y) for y in range(50) for x in range(50))


def checks():
    intcode.self_test()
    assert square(lambda x, y: x >= y, 3) == 20000
    assert square(lambda x, y: x >= 2 and y >= 1 and (x, y) != (3, 2), 2) == 20003
    assert beam(intcode.parse('3,100,3,101,7,100,101,102,1008,102,0,102,4,102,99'), 4, 3)
