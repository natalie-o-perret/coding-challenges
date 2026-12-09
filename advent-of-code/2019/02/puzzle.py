import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from intcode import VM, parse


def alarm(program, noun, verb):
    vm = VM(program)
    vm.memory[1], vm.memory[2] = noun, verb
    while True:
        state, _ = vm.run()
        if state == "halted":
            return vm.memory.get(0, 0)
        if state == "blocked":
            raise ValueError("unexpected input")


def search(program, target):
    for noun in range(100):
        for verb in range(100):
            if alarm(program, noun, verb) == target:
                return 100 * noun + verb
    raise ValueError("no noun and verb")


def solve(text, part):
    program = parse(text)
    return alarm(program, 12, 2) if part == 1 else search(program, 19690720)


def check():
    assert alarm([1, 0, 0, 0, 99], 0, 0) == 2
    assert search([1, 0, 0, 0, 99], 2) == 0
    return True
