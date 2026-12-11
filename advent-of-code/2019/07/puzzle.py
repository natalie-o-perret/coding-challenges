import sys
from itertools import permutations
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from intcode import VM, execute, parse


def signal(program, phases, feedback):
    if not feedback:
        value = 0
        for phase in phases:
            outputs = execute(program, [phase, value])
            if not outputs:
                raise ValueError("amplifier produced no output")
            value = outputs[-1]
        return value
    machines = [VM(program, [phase]) for phase in phases]
    machines[0].inputs.append(0)
    last = None
    while not machines[-1].halted:
        progress = False
        for i, vm in enumerate(machines):
            if vm.halted:
                continue
            state, value = vm.run()
            if state == "output":
                machines[(i + 1) % 5].inputs.append(value)
                if i == 4:
                    last = value
                progress = True
            elif state == "halted":
                progress = True
        if not progress and not machines[-1].halted:
            raise ValueError("amplifier deadlock")
    if last is None:
        raise ValueError("no feedback output")
    return last


def solve(text, part):
    program = parse(text)
    return max(signal(program, phases, part == 2) for phases in permutations(range(5) if part == 1 else range(5, 10)))


def check():
    assert solve("3,15,3,16,1002,16,10,16,1,16,15,15,4,15,99,0,0", 1) == 43210
    assert solve("3,26,1001,26,-4,26,3,27,1002,27,2,27,1,27,26,27,4,27,1001,28,-1,28,1005,28,6,99,0,0,5", 2) == 139629729
    return True
