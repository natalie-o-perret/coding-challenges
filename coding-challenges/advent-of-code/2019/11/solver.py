import sys

sys.path.insert(0, "../..")
import intcode


def paint(program, initial):
    vm = intcode.VM(program)
    panels, painted = {(0, 0): initial}, set()
    x = y = direction = 0
    pending = []
    directions = [(0, -1), (1, 0), (0, 1), (-1, 0)]
    while True:
        state, value = vm.run()
        if state == "halted":
            if pending:
                raise ValueError("Incomplete paint pair")
            return panels, painted
        if state == "blocked":
            if pending:
                raise ValueError("Input during paint pair")
            vm.inputs.append(panels.get((x, y), 0))
        elif state == "output":
            if value not in (0, 1):
                raise ValueError("Invalid paint or turn")
            pending.append(value)
            if len(pending) == 2:
                panels[x, y] = pending[0]
                painted.add((x, y))
                direction = (direction + (1 if pending[1] else -1)) % 4
                dx, dy = directions[direction]
                x, y = x + dx, y + dy
                pending.clear()


def render(panels):
    white = {p for p, colour in panels.items() if colour == 1}
    if not white:
        return ""
    return "\n".join(
        "".join(
            "#" if (x, y) in white else " "
            for x in range(min(p[0] for p in white), max(p[0] for p in white) + 1)
        ).rstrip()
        for y in range(min(p[1] for p in white), max(p[1] for p in white) + 1)
    )


def solve(text, part):
    panels, painted = paint(intcode.parse(text), int(part == 2))
    return len(painted) if part == 1 else render(panels)


def self_test():
    panels, painted = paint([3, 100, 104, 1, 104, 1, 3, 100, 104, 1, 104, 0, 99], 0)
    assert len(painted) == 2 and render(panels) == "##"
    assert render(paint([104, 0, 104, 0, 99], 1)[0]) == ""
    assert len(paint([99], 1)[1]) == 0
