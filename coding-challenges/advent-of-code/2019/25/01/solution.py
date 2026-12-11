import re
import sys
from collections import deque
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from intcode import VM, parse, self_test


def password(text):
    match = re.search(r"typing (\d+) on the keypad", text)
    return match.group(1) if match else None


def room(text):
    names = re.findall(r"^== (.+) ==$", text, re.MULTILINE)
    if not names:
        raise ValueError("missing room description")
    tail = text[text.rfind("== " + names[-1] + " ==") :]
    return names[-1], section(tail, "Doors here lead:"), section(tail, "Items here:")


def section(text, heading):
    lines = text.splitlines()
    if heading not in lines:
        return []
    values = []
    for line in lines[lines.index(heading) + 1 :]:
        if not line.startswith("- "):
            break
        values.append(line[2:])
    return values


def exchange(vm, command=None):
    if command is not None:
        vm.inputs.extend(map(ord, command + "\n"))
    output = []
    # shortcut: bounded trials reject non-terminating traps, raise limits for larger adventures
    while len(output) < 100_000:
        state, value = vm.run_limited(1_000_000)
        if state != "output":
            return "".join(output), state
        if not 0 <= value < 128:
            raise ValueError("non-ASCII adventure output")
        output.append(chr(value))
    return "".join(output), "running"


def safe_item(snapshot, item):
    trial = snapshot.copy()
    _, state = exchange(trial, "take " + item)
    if state != "blocked":
        return False
    text, state = exchange(trial, "inv")
    if state != "blocked" or item not in section(text, "Items in your inventory:"):
        return False
    _, state = exchange(trial, "drop " + item)
    if state != "blocked":
        return False
    text, state = exchange(trial, "inv")
    return state == "blocked" and item not in section(text, "Items in your inventory:")


def path(graph, start, target):
    queue = deque([(start, [])])
    seen = {start}
    while queue:
        current, route = queue.popleft()
        if current == target:
            return route
        for direction, neighbour in graph[current].items():
            if neighbour not in seen:
                seen.add(neighbour)
                queue.append((neighbour, route + [direction]))
    raise ValueError("disconnected adventure map")


def solve(source):
    initial = VM(parse(source))
    text, state = exchange(initial)
    if password(text):
        return password(text)
    if state != "blocked":
        raise ValueError("adventure did not request a command")
    first, _, _ = room(text)
    snapshots = {first: initial.copy()}
    descriptions = {first: text}
    graph = {first: {}}
    queue = deque([first])
    items = []
    checkpoint = None
    while queue:
        current = queue.popleft()
        _, doors, contents = room(descriptions[current])
        for item in contents:
            if safe_item(snapshots[current], item):
                items.append((current, item))
        for direction in doors:
            if direction not in ("north", "south", "east", "west"):
                raise ValueError("unknown adventure direction")
            trial = snapshots[current].copy()
            reply, status = exchange(trial, direction)
            code = password(reply)
            if code:
                return code
            if status != "blocked":
                raise ValueError("movement did not return to a prompt")
            if "Alert!" in reply:
                checkpoint = (current, direction)
                continue
            destination, _, _ = room(reply)
            graph[current][direction] = destination
            if destination not in snapshots:
                snapshots[destination] = trial
                descriptions[destination] = reply
                graph[destination] = {}
                queue.append(destination)
    if checkpoint is None:
        raise ValueError("pressure floor not found")
    vm, current = initial.copy(), first

    def travel(target):
        nonlocal current
        for direction in path(graph, current, target):
            reply, status = exchange(vm, direction)
            if status != "blocked":
                raise ValueError("failed to follow explored route")
            current, _, _ = room(reply)
        if current != target:
            raise ValueError("route reached the wrong room")

    for location, item in items:
        travel(location)
        _, status = exchange(vm, "take " + item)
        if status != "blocked":
            raise ValueError("safe item could not be collected")
    travel(checkpoint[0])
    inventory, status = exchange(vm, "inv")
    held = section(inventory, "Items in your inventory:")
    if status != "blocked" or set(held) != {item for _, item in items}:
        raise ValueError("collected inventory does not match safe items")
    for mask in range(1 << len(held)):
        trial = vm.copy()
        for index, item in enumerate(held):
            if not (mask >> index) & 1:
                _, status = exchange(trial, "drop " + item)
                if status != "blocked":
                    raise ValueError("could not prepare inventory subset")
        reply, _ = exchange(trial, checkpoint[1])
        code = password(reply)
        if code:
            return code
    raise ValueError("no inventory subset passed the pressure floor")


if __name__ == "__main__":
    self_test()
    assert password("typing 98765 on the keypad") == "98765"
    assert password("Room 42") is None
    assert room(
        "== Old ==\n\n== Dock ==\nDoors here lead:\n- east\n\nItems here:\n- coin\n"
    )[0:2] == ("Dock", ["east"])
    assert exchange(VM([1105, 1, 0]))[1] == "running"
    print("Python: " + solve(Path("../input.txt").read_text()))
