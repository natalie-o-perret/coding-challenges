"""Resumable Intcode with sparse memory and explicit scheduling events."""

from collections import deque


def parse(source):
    words = source.strip().split(",")
    if not words or any(not word.strip() for word in words):
        raise ValueError("empty Intcode word")
    return [int(word) for word in words]


class VM:
    def __init__(self, program, inputs=()):
        self.memory = dict(enumerate(program))
        self.inputs = deque(inputs)
        self.ip = self.base = 0
        self.halted = False

    def copy(self):
        other = VM(())
        other.memory = self.memory.copy()
        other.inputs = self.inputs.copy()
        other.ip, other.base, other.halted = self.ip, self.base, self.halted
        return other

    def read(self, address):
        if address < 0:
            raise ValueError("negative Intcode address")
        return self.memory.get(address, 0)

    def write(self, address, value):
        if address < 0:
            raise ValueError("negative Intcode address")
        self.memory[address] = value

    def run(self):
        return self.run_limited(None)

    def run_limited(self, budget):
        if self.halted:
            return "halted", None
        steps = 0
        while budget is None or steps < budget:
            instruction = self.read(self.ip)
            if instruction < 0:
                raise ValueError("negative Intcode instruction")
            opcode = instruction % 100

            def address(offset, writing=False, instruction=instruction):
                mode = instruction // (10 ** (offset + 1)) % 10
                raw = self.read(self.ip + offset)
                if mode == 0:
                    result = raw
                elif mode == 2:
                    result = self.base + raw
                elif mode == 1 and not writing:
                    result = self.ip + offset
                else:
                    raise ValueError("invalid Intcode parameter mode")
                if result < 0:
                    raise ValueError("negative Intcode address")
                return result

            def value(offset):
                return self.read(address(offset))

            steps += 1
            if opcode == 99:
                self.halted = True
                return "halted", None
            if opcode in (1, 2, 7, 8):
                a, b = value(1), value(2)
                target = address(3, True)
                result = (
                    a + b
                    if opcode == 1
                    else a * b
                    if opcode == 2
                    else int(a < b)
                    if opcode == 7
                    else int(a == b)
                )
                self.write(target, result)
                self.ip += 4
            elif opcode == 3:
                target = address(1, True)
                if not self.inputs:
                    return "blocked", None
                self.write(target, self.inputs.popleft())
                self.ip += 2
            elif opcode == 4:
                result = value(1)
                self.ip += 2
                return "output", result
            elif opcode in (5, 6):
                condition, target = value(1), value(2)
                if (condition != 0) == (opcode == 5):
                    if target < 0:
                        raise ValueError("negative Intcode jump")
                    self.ip = target
                else:
                    self.ip += 3
            elif opcode == 9:
                self.base += value(1)
                self.ip += 2
            else:
                raise ValueError(f"invalid Intcode opcode {opcode}")
        return "running", None


def execute(program, inputs=()):
    machine = VM(program, inputs)
    outputs = []
    while True:
        state, value = machine.run()
        if state == "output":
            outputs.append(value)
        elif state == "halted":
            return outputs
        else:
            raise ValueError("Intcode requested more input")


def self_test():
    compare = parse(
        "3,21,1008,21,8,20,1005,20,22,107,8,21,20,1006,20,31,1106,0,36,98,0,0,1002,21,125,20,4,20,1105,1,46,104,999,1105,1,46,1101,1000,1,20,4,20,1105,1,46,98,99"
    )
    assert [execute(compare, [n])[0] for n in (7, 8, 9)] == [999, 1000, 1001]
    queued = VM([3, 0, 3, 1, 4, 0, 4, 1, 99], [42, 9])
    copied = queued.copy()
    assert queued.run() == copied.run() == ("output", 42)
    assert queued.run() == copied.run() == ("output", 9)
    quine = parse("109,1,204,-1,1001,100,1,100,1008,100,16,101,1006,101,0,99")
    assert execute(quine) == quine
    assert execute(parse("1102,34915192,34915192,7,4,7,99,0")) == [1219070632396864]
    machine = VM(parse("109,1000000000,203,7,204,7,99"))
    assert machine.run() == ("blocked", None)
    branch = machine.copy()
    machine.inputs.extend([42])
    branch.inputs.extend([9])
    assert machine.run() == ("output", 42)
    assert branch.run() == ("output", 9)
    assert machine.run() == machine.run() == ("halted", None)
    assert execute([4, 1000000000, 99]) == [0]
    assert VM([1105, 1, 0]).run_limited(10) == ("running", None)
    for bad in ([42], [103, 0, 99], [109, -1, 204, 0, 99], [1105, 1, -1]):
        try:
            VM(bad).run()
        except ValueError:
            pass
        else:
            raise AssertionError("invalid Intcode accepted")
