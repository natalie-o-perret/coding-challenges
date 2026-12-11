def possible(target, numbers, concat):
    if len(numbers) == 1: return target == numbers[0]
    n = numbers[-1]
    rest = numbers[:-1]
    if target >= n and possible(target-n,rest,concat): return True
    if n == 0:
        if target == 0: return True
    elif target % n == 0 and possible(target//n,rest,concat): return True
    scale = 10 ** len(str(n))
    return concat and target % scale == n and possible(target//scale,rest,concat)

def solve(source, part2):
    total = 0
    for line in source.splitlines():
        target, values = line.split(':')
        target, numbers = int(target),list(map(int,values.split()))
        assert target >= 0 and numbers and all(n >= 0 for n in numbers), 'invalid equation'
        if possible(target,numbers,part2): total += target
    return total

if __name__ == "__main__":
    assert solve('10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n', False) == 30
    assert solve('10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n', True) == 168
    from pathlib import Path
    print("Python:", solve(Path("../input.txt").read_text(), False))
