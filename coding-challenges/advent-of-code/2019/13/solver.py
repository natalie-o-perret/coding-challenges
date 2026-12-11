import sys

sys.path.insert(0, "../..")
import intcode


def play(program, free):
    vm = intcode.VM(program)
    if free:
        vm.memory[0] = 2
    tiles, pending, score, ball, paddle = {}, [], 0, 0, 0
    while True:
        state, value = vm.run()
        if state == "halted":
            if pending:
                raise ValueError("Incomplete tile")
            return sum(tile == 2 for tile in tiles.values()), score
        if state == "blocked":
            if not free or pending:
                raise ValueError("Unexpected joystick input")
            vm.inputs.append((ball > paddle) - (ball < paddle))
        elif state == "output":
            pending.append(value)
            if len(pending) == 3:
                x, y, tile = pending
                if (x, y) == (-1, 0):
                    score = tile
                else:
                    if x < 0 or y < 0 or tile not in range(5):
                        raise ValueError("Invalid tile")
                    tiles[x, y] = tile
                    if tile == 3:
                        paddle = x
                    elif tile == 4:
                        ball = x
                pending.clear()


def solve(text, part):
    blocks, score = play(intcode.parse(text), part == 2)
    return blocks if part == 1 else score


def self_test():
    assert play([104, 0, 104, 0, 104, 2, 104, 0, 104, 0, 104, 0, 99], False) == (0, 0)
    assert play(
        [2, 50, 51, 52, 104, 2, 104, 0, 104, 4, 3, 53, 104, -1, 104, 0, 4, 53, 99], True
    ) == (0, 1)
