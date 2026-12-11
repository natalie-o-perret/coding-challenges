import re


def solve(source):
    clay = set()
    for line in source.strip().splitlines():
        match = re.fullmatch(r'([xy])=(\d+), ([xy])=(\d+)\.\.(\d+)', line)
        if not match or match[1] == match[3]:
            raise ValueError('Invalid vein')
        fixed, lo, hi = int(match[2]), int(match[4]), int(match[5])
        if lo > hi:
            raise ValueError('Reversed vein')
        clay.update((fixed, n) if match[1] == 'x' else (n, fixed) for n in range(lo, hi + 1))
    if not clay:
        raise ValueError('No clay')
    ymin, ymax = min(y for _, y in clay), max(y for _, y in clay)
    flowing, settled = set(), set()
    # Explicit fill frames avoid a call-stack limit on deep veins.
    frames = [[500, 0, 0, 500, 500, False, False]]
    result = False
    while frames:
        frame = frames[-1]
        x, y, phase, n, left, closed_left, closed_right = frame
        if phase == 0:
            if y > ymax or (x, y) in clay or (x, y) in settled:
                result = y <= ymax
                frames.pop()
            else:
                flowing.add((x, y))
                frame[2] = 1
                frames.append([x, y + 1, 0, x, x, False, False])
        elif phase == 1:
            if not result:
                frames.pop()
            else:
                frame[2] = 2
        elif phase in (2, 4):
            direction = -1 if phase == 2 else 1
            if (n + direction, y) in clay:
                if phase == 2:
                    frame[4:6] = [n, True]
                    frame[2:4] = [4, x]
                else:
                    frame[2], frame[6] = 6, True
            else:
                n += direction
                flowing.add((n, y))
                frame[2:4] = [phase + 1, n]
                frames.append([n, y + 1, 0, n, n, False, False])
        elif phase in (3, 5):
            if result:
                frame[2] = phase - 1
            elif phase == 3:
                frame[4:6] = [n, False]
                frame[2:4] = [4, x]
            else:
                frame[2], frame[6] = 6, False
        else:
            result = closed_left and closed_right
            if result:
                settled.update((i, y) for i in range(left, n + 1))
            frames.pop()
    return sum(ymin <= y <= ymax for _, y in flowing | settled), sum(ymin <= y <= ymax for _, y in settled)


SAMPLE = 'x=495, y=2..7\ny=7, x=495..501\nx=501, y=3..7\nx=498, y=2..4\nx=506, y=1..2\nx=498, y=10..13\nx=504, y=10..13\ny=13, x=498..504'


def check():
    assert solve('x=498, y=1..2\nx=501, y=1..3\ny=3, x=500..501') == (4, 0)
    assert solve(SAMPLE) == (57, 29)
    assert solve('y=2, x=499..501') == (2, 0)
    assert solve('x=499, y=1..3\nx=501, y=1..3\ny=3, x=499..501') == (8, 2)
